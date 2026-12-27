# frozen_string_literal: true

module Letters
  class SharedAccessService
    def self.call(token)
      new(token).call
    end

    def initialize(token)
      @token = token
    end

    def call
      return ServiceResult.failure(:not_found) if @token.blank?

      letter = Letter.find_signed(@token.to_s, purpose: :recipient_access)
      unless letter.present? && letter.to_other_recipient? && letter.delivered?
        return ServiceResult.failure(:not_found)
      end

      if letter.opened_at.nil?
        letter.update!(opened_at: Time.current)

        AuditLog.record!(
          action: "letter.opened_by_recipient",
          auditable: letter,
          actor_email: letter.recipient_email,
          metadata: {
            via: "shared_link",
            opened_at: letter.opened_at.iso8601
          }
        )

        Analytics::PosthogService.track(
          event: "letter_opened",
          email: letter.recipient_email,
          properties: {
            letter_id: letter.id.to_s,
            via: "shared_link",
            language: letter.language
          }
        )
      end

      Analytics::PosthogService.track(
        event: "shared_letter_viewed",
        email: letter.recipient_email,
        properties: {
          letter_id: letter.id.to_s,
          is_opened: true,
          language: letter.language
        }
      )

      ServiceResult.success(letter: letter)
    end

    Result = ServiceResult
  end
end
