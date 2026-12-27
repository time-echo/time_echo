# frozen_string_literal: true

module Letters
  class OpenSharedService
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

      if letter.opened_at.blank?
        letter.opened_at ||= Time.current
        letter.save!

        AuditLog.record!(
          action: "letter.opened_by_recipient",
          auditable: letter,
          actor_email: letter.recipient_email,
          metadata: {
            opened_at: letter.opened_at.iso8601,
            via: "shared_link"
          }
        )

        Analytics::TrackEventService.call("letter_opened", { letter_id: letter.id, via: "shared_link" })

        Analytics::PosthogService.track(
          event: "letter_opened",
          email: letter.recipient_email,
          properties: {
            letter_id: letter.id.to_s,
            via: "shared_link",
            is_recipient_letter: true,
            language: letter.language
          }
        )
      end

      ServiceResult.success(letter: letter)
    end

    Result = ServiceResult
  end
end
