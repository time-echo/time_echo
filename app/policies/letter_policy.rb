# frozen_string_literal: true

class LetterPolicy
  attr_reader :user_email, :letter

  def initialize(user_email, letter)
    @user_email = user_email
    @letter = letter
  end

  def sender?
    secure_email_match?(user_email, letter&.email)
  end

  def recipient?
    return false unless letter&.to_other_recipient?

    secure_email_match?(user_email, letter.recipient_email)
  end

  def viewer_role
    return nil if letter.nil?
    return "self" if sender? && letter.for_self?
    return "sender" if sender?
    return "recipient" if recipient?

    nil
  end

  def show?
    return false if letter.nil?

    sender? || (recipient? && letter.delivered?)
  end

  def archive?
    return false if letter.nil?
    return sender? if letter.for_self?

    (sender? && !letter.delivered?) || (recipient? && letter.delivered?)
  end

  def restore?
    return false if letter.nil?
    return sender? if letter.for_self?

    (sender? && !letter.delivered?) || (recipient? && letter.delivered?)
  end

  def destroy?
    return false if letter.nil?
    return sender? if letter.for_self?

    sender? && !letter.delivered?
  end

  def open?
    return false if letter.nil? || !letter.delivered?

    (sender? && letter.for_self?) || recipient?
  end

  def update_note?
    return false if letter.nil?

    sender? && letter.for_self?
  end

  def update_predictions?
    return false if letter.nil?

    show? && sender? && letter.for_self?
  end

  alias_method :delete?, :destroy?

  private

  def secure_email_match?(email_a, email_b)
    return false if email_a.blank? || email_b.blank?

    normalized_a = email_a.to_s.strip.downcase
    normalized_b = email_b.to_s.strip.downcase

    return false unless normalized_a.bytesize == normalized_b.bytesize

    Rack::Utils.secure_compare(normalized_a, normalized_b)
  end
end
