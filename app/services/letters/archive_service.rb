# frozen_string_literal: true

module Letters
  class ArchiveService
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
      return ServiceResult.failure(:cannot_archive_delivered) unless policy.archive?

      if policy.recipient?
        archive_for_recipient(letter)
      else
        archive_for_sender(letter)
      end
    end

    private

    def archive_for_recipient(letter)
      return ServiceResult.failure(:cannot_archive_delivered) if letter.recipient_archived?

      letter.update!(recipient_archived_at: Time.current)

      AuditLog.record!(
        action: "letter.archived_by_recipient",
        auditable: letter,
        actor_email: @current_user_email,
        metadata: {
          recipient_archived_at: letter.recipient_archived_at.iso8601
        }
      )

      Analytics::TrackEventService.call("letter_archived", { letter_id: letter.id, email: @current_user_email })

      ServiceResult.success(letter: letter)
    end

    def archive_for_sender(letter)
      return ServiceResult.failure(:cannot_archive_delivered) unless letter.can_archive?

      from_status = letter.status
      letter.archive!

      AuditLog.record!(
        action: "letter.archived",
        auditable: letter,
        actor_email: @current_user_email,
        metadata: {
          from_status: from_status,
          to_status: "archived"
        }
      )

      Analytics::TrackEventService.call("letter_archived", { letter_id: letter.id, email: letter.email })

      ServiceResult.success(letter: letter)
    end

    def find_letter
      Letter.find_signed(@id_or_signed_id.to_s) || Letter.find_by(id: @id_or_signed_id)
    end

    Result = ServiceResult
  end
end
