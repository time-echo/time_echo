# frozen_string_literal: true

module Letters
  class CreateService
    def self.call(params:, current_user_email: nil)
      new(params: params, current_user_email: current_user_email).call
    end

    def initialize(params:, current_user_email: nil)
      @params = params.to_h.with_indifferent_access
      @current_user_email = current_user_email
    end

    def call
      if @current_user_email.present?
        @params[:email] = @current_user_email
      end

      if targeting_other_recipient?
        return ServiceResult.failure(:unauthorized) if @current_user_email.blank?

        user = User.find_by(email: effective_sender_email)
        if user&.has_password? && user.email_verified_at.nil?
          return ServiceResult.failure(:unverified_email)
        end
      end

      form = LetterForm.new(@params.merge(current_user_email: @current_user_email))
      if form.save
        letter = form.letter

        AuditLog.record!(
          action: "letter.created",
          auditable: letter,
          actor_email: letter.email,
          metadata: {
            scheduled_at: letter.scheduled_at&.iso8601,
            language: letter.language,
            timezone: letter.timezone,
            predictions_count: letter.predictions.size,
            special_date_slug: letter.special_date&.slug,
            question_answers_count: letter.question_answers.size,
            is_recipient_letter: letter.to_other_recipient?
          }
        )

        LetterMailer.stamped_confirmation(letter).deliver_later

        horizon_days = letter.scheduled_at.present? ? ((letter.scheduled_at - Time.current) / 1.day).ceil : 0
        Analytics::PosthogService.track(
          event: "letter_scheduled",
          email: letter.email,
          properties: {
            letter_id: letter.id.to_s,
            status: letter.status,
            language: letter.language,
            timezone: letter.timezone,
            has_stamp: letter.stamp_id.present?,
            special_date_slug: letter.special_date&.slug,
            question_answers_count: letter.question_answers.size,
            predictions_count: letter.predictions.size,
            has_emotional_snapshot: letter.emotional_snapshot.present?,
            is_recipient_letter: letter.to_other_recipient?,
            delivery_horizon_days: [ horizon_days, 0 ].max
          }
        )

        ServiceResult.success(letter: letter, form: form)
      else
        ServiceResult.failure(:invalid, errors: form.errors, form: form)
      end
    end

    Result = ServiceResult

    private

    def effective_sender_email
      (@current_user_email.presence || @params[:email]).to_s.strip.downcase.presence
    end

    def raw_recipient_email
      (@params[:recipient_email] || @params[:recipientEmail]).to_s.strip.downcase.presence
    end

    def targeting_other_recipient?
      raw_recipient_email.present? && raw_recipient_email != effective_sender_email
    end
  end
end
