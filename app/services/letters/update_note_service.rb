# frozen_string_literal: true

module Letters
  class UpdateNoteService
    def self.call(id_or_signed_id:, current_user_email:, note:)
      new(id_or_signed_id: id_or_signed_id, current_user_email: current_user_email, note: note).call
    end

    def initialize(id_or_signed_id:, current_user_email:, note:)
      @id_or_signed_id = id_or_signed_id
      @current_user_email = current_user_email
      @note = note
    end

    def call
      letter = Letter.find_signed(@id_or_signed_id.to_s) || Letter.find_by(id: @id_or_signed_id)
      return ServiceResult.failure(:not_found) if letter.nil?

      policy = LetterPolicy.new(@current_user_email, letter)
      return ServiceResult.failure(:not_found) unless policy.show?

      if letter.pending? || letter.queued?
        letter.errors.add(:note_from_today, "cannot be added before the letter is delivered")
        return ServiceResult.failure(:invalid, errors: letter.errors)
      end

      cleaned = @note.to_s.strip.presence
      letter.note_from_today = cleaned
      letter.note_from_today_updated_at = cleaned.present? ? Time.current : nil

      if letter.save
        AuditLog.record!(
          action: "letter.note_updated",
          auditable: letter,
          actor_email: @current_user_email,
          metadata: { has_note: cleaned.present? }
        )
        ServiceResult.success(letter: letter)
      else
        ServiceResult.failure(:invalid, errors: letter.errors)
      end
    end

    Result = ServiceResult
  end
end
