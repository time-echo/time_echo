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

      Analytics::PosthogService.track(
        event: "shared_letter_viewed",
        email: letter.recipient_email,
        properties: {
          letter_id: letter.id.to_s,
          is_opened: letter.opened_at.present?,
          language: letter.language
        }
      )

      ServiceResult.success(letter: letter)
    end

    Result = ServiceResult
  end
end
