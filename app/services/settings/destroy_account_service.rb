# frozen_string_literal: true

module Settings
  class DestroyAccountService
    ANONYMIZED_SENDER_EMAIL = "deleted-sender@timeecho.invalid"

    def self.call(email)
      new(email).call
    end

    def initialize(email)
      @email = email
    end

    def call
      ActiveRecord::Base.transaction do
        letters = Letter.where(email: @email).to_a

        letters.each do |letter|
          if letter.to_other_recipient? && letter.delivered?
            letter.update_columns(email: ANONYMIZED_SENDER_EMAIL, updated_at: Time.current)
            AuditLog.record!(
              action: "letter.sender_anonymized",
              auditable: letter,
              actor_email: @email,
              metadata: {
                letter_id: letter.id,
                delivered_at: letter.delivered_at&.iso8601
              }
            )
          else
            AuditLog.record!(
              action: "letter.deleted",
              auditable: nil,
              actor_email: @email,
              metadata: {
                letter_id: letter.id,
                scheduled_at: letter.scheduled_at&.iso8601,
                status_at_deletion: letter.status
              }
            )
            letter.destroy!
          end
        end

        SessionToken.where(email: @email).delete_all
        User.find_by(email: @email)&.destroy!
        AnalyticsEvent.where("metadata ->> 'email' = ?", @email).delete_all
      end

      ServiceResult.success
    end

    Result = ServiceResult
  end
end
