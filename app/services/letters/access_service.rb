# frozen_string_literal: true

module Letters
  class AccessService
    def self.call(id_or_signed_id, current_user_email, include_archived: false)
      new(id_or_signed_id, current_user_email, include_archived: include_archived).call
    end

    def initialize(id_or_signed_id, current_user_email, include_archived: false)
      @id_or_signed_id = id_or_signed_id
      @current_user_email = current_user_email
      @include_archived = include_archived
    end

    def call
      letter = find_letter
      return ServiceResult.failure(:not_found) if letter.nil?

      policy = LetterPolicy.new(@current_user_email, letter)
      return ServiceResult.failure(:not_found) unless policy.show?

      if !@include_archived && hidden_as_archived?(letter, policy)
        return ServiceResult.failure(:not_found)
      end

      countdown = letter.pending?
      viewer_role = policy.viewer_role

      if letter.delivered? && letter.opened_at.nil? &&
         (policy.recipient? || (letter.for_self? && letter.emotional_snapshot.blank? && letter.predictions.empty?))
        letter.update!(opened_at: Time.current)

        AuditLog.record!(
          action: policy.recipient? ? "letter.opened_by_recipient" : "letter.opened",
          auditable: letter,
          actor_email: @current_user_email,
          metadata: {
            via: "authenticated",
            opened_at: letter.opened_at.iso8601
          }
        )

        Analytics::PosthogService.track(
          event: "letter_opened",
          email: @current_user_email,
          properties: {
            letter_id: letter.id.to_s,
            via: "authenticated",
            language: letter.language
          }
        )
      end

      Analytics::PosthogService.track(
        event: "letter_viewed",
        email: @current_user_email.presence || letter.email,
        properties: {
          letter_id: letter.id.to_s,
          status: letter.status,
          is_locked: countdown,
          is_opened: letter.opened_at.present?,
          viewer_role: viewer_role
        }
      )

      ServiceResult.success(letter: letter, countdown: countdown, viewer_role: viewer_role)
    end

    private

    def hidden_as_archived?(letter, policy)
      policy.recipient? ? letter.recipient_archived? : letter.archived?
    end

    def find_letter
      Letter.find_signed(@id_or_signed_id.to_s) || Letter.find_by(id: @id_or_signed_id)
    end

    Result = ServiceResult
  end
end
