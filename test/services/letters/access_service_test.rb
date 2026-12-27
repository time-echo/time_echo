require "test_helper"

class Letters::AccessServiceTest < ActiveSupport::TestCase
  setup do
    @user = "user@example.com"
  end

  test "returns not_found for missing letter" do
    result = Letters::AccessService.call(999, @user)
    assert_not result.success?
    assert_equal :not_found, result.error
  end

  test "returns success for owned letter" do
    letter = Letter.new(title: "Test", email: @user, content: "Hello", deliver_at: 1.day.ago, status: "delivered")
    letter.save!(validate: false)
    result = Letters::AccessService.call(letter.id, @user)
    assert result.success?
    assert_equal letter, result.letter
    assert_not result.countdown?
  end

  test "returns countdown for pending letter" do
    letter = Letter.new(title: "Test", email: @user, content: "Hello", deliver_at: 1.day.from_now, status: "pending")
    letter.save!(validate: false)
    result = Letters::AccessService.call(letter.id, @user)
    assert result.success?
    assert result.countdown?
  end

  test "returns not_found for letter found but policy denies" do
    letter = Letter.new(title: "Test", email: @user, content: "Hello", deliver_at: 1.day.ago, status: "delivered")
    letter.save!(validate: false)

    original_show = LetterPolicy.instance_method(:show?)
    LetterPolicy.class_eval do
      alias_method :original_show?, :show?
      define_method(:show?) { |*| false }
    end

    result = Letters::AccessService.call(letter.id, @user)
    assert_not result.success?
    assert_equal :not_found, result.error
  ensure
    LetterPolicy.class_eval do
      alias_method :show?, :original_show?
      remove_method :original_show?
    end
  end

  test "returns success for owned letter accessed via signed_id" do
    letter = Letter.new(title: "Test", email: @user, content: "Hello", deliver_at: 1.day.ago, status: "delivered")
    letter.save!(validate: false)
    result = Letters::AccessService.call(letter.signed_id, @user)
    assert result.success?
    assert_equal letter, result.letter
  end

  test "returns not_found for signed_id when user is not owner" do
    letter = Letter.new(title: "Test", email: @user, content: "Hello", deliver_at: 1.day.ago, status: "delivered")
    letter.save!(validate: false)
    result = Letters::AccessService.call(letter.signed_id, "other@example.com")
    assert_not result.success?
    assert_equal :not_found, result.error
  end

  test "returns not_found for signed_id when user is nil" do
    letter = Letter.new(title: "Test", email: @user, content: "Hello", deliver_at: 1.day.ago, status: "delivered")
    letter.save!(validate: false)
    result = Letters::AccessService.call(letter.signed_id, nil)
    assert_not result.success?
    assert_equal :not_found, result.error
  end

  test "returns not_found for archived letter" do
    letter = Letter.new(title: "Test", email: @user, content: "Hello", deliver_at: 1.day.ago, status: "archived")
    letter.save!(validate: false)
    result = Letters::AccessService.call(letter.id, @user)
    assert_not result.success?
    assert_equal :not_found, result.error
  end

  test "returns viewer_role for self, sender, and recipient and enforces surprise delivery" do
    pending_gift = Letter.new(
      title: "Pending Gift",
      email: @user,
      recipient_email: "friend@example.com",
      content: "Surprise",
      deliver_at: 1.year.from_now,
      status: "pending"
    )
    pending_gift.save!(validate: false)

    sender_result = Letters::AccessService.call(pending_gift.id, @user)
    assert sender_result.success?
    assert_equal "sender", sender_result.viewer_role

    recipient_pending_result = Letters::AccessService.call(pending_gift.id, "friend@example.com")
    assert_not recipient_pending_result.success?
    assert_equal :not_found, recipient_pending_result.error

    pending_gift.update_columns(status: "delivered", delivered_at: Time.current)

    recipient_delivered_result = Letters::AccessService.call(pending_gift.id, "friend@example.com")
    assert recipient_delivered_result.success?
    assert_equal "recipient", recipient_delivered_result.viewer_role

    pending_gift.update_columns(recipient_archived_at: Time.current)
    archived_hidden = Letters::AccessService.call(pending_gift.id, "friend@example.com", include_archived: false)
    assert_not archived_hidden.success?
    assert_equal :not_found, archived_hidden.error

    archived_included = Letters::AccessService.call(pending_gift.id, "friend@example.com", include_archived: true)
    assert archived_included.success?
  end
end
