# frozen_string_literal: true

module Letters
  class OpenService
    def self.call(id_or_signed_id, current_user_email)
      new(id_or_signed_id, current_user_email).call
    end

    def initialize(id_or_signed_id, current_user_email)
      @id_or_signed_id = id_or_signed_id
      @current_user_email = current_user_email
    end

    def call
      letter = find_letter
      return ServiceResult.failure(:not_found) if letter.nil?

      policy = LetterPolicy.new(@current_user_email, letter)
      return ServiceResult.failure(:not_found) unless policy.show?

      unless policy.open?
        return ServiceResult.failure(letter.delivered? ? :forbidden : :cannot_open)
      end

      if letter.opened_at.blank?
        letter.update!(opened_at: Time.current)

        AuditLog.record!(
          action: policy.recipient? ? "letter.opened_by_recipient" : "letter.opened",
          auditable: letter,
          actor_email: @current_user_email,
          metadata: {
            opened_at: letter.opened_at.iso8601,
            viewer_role: policy.viewer_role
          }
        )

        Analytics::TrackEventService.call("letter_opened", { letter_id: letter.id, email: @current_user_email })

        Analytics::PosthogService.track(
          event: "letter_opened",
          email: @current_user_email,
          properties: {
            letter_id: letter.id.to_s,
            viewer_role: policy.viewer_role,
            is_recipient_letter: letter.to_other_recipient?,
            language: letter.language
          }
        )
      end

      ServiceResult.success(letter: letter, viewer_role: policy.viewer_role)
    end

    private

    def find_letter
      Letter.find_signed(@id_or_signed_id.to_s) || Letter.find_by(id: @id_or_signed_id)
    end

    Result = ServiceResult
  end
end
