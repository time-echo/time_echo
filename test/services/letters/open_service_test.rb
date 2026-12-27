# frozen_string_literal: true

require "test_helper"

class Letters::OpenServiceTest < ActiveSupport::TestCase
  test "allows authenticated recipient to open delivered letter and forbids sender of recipient letter" do
    sender = "sender@example.com"
    recipient = "recipient@example.com"
    letter = Letter.new(
      title: "Delivered Gift",
      email: sender,
      recipient_email: recipient,
      content: "Warm note",
      scheduled_at: 1.day.ago,
      delivered_at: 1.day.ago,
      status: "delivered"
    )
    letter.save!(validate: false)

    sender_result = Letters::OpenService.call(letter.id, sender)
    assert_not sender_result.success?
    assert_equal :forbidden, sender_result.error
    assert_nil letter.reload.opened_at

    assert_difference -> { AuditLog.for_action("letter.opened_by_recipient").count } => 1 do
      recipient_result = Letters::OpenService.call(letter.id, recipient)
      assert recipient_result.success?
      assert_equal "recipient", recipient_result.viewer_role
      assert_not_nil letter.reload.opened_at
    end
  end

  test "returns not_found for stranger or recipient before delivery" do
    pending_letter = Letter.new(
      title: "Pending Gift",
      email: "sender@example.com",
      recipient_email: "recipient@example.com",
      content: "Secret",
      scheduled_at: 1.year.from_now,
      status: "pending"
    )
    pending_letter.save!(validate: false)

    assert_equal :not_found, Letters::OpenService.call(pending_letter.id, "recipient@example.com").error
    assert_equal :not_found, Letters::OpenService.call(pending_letter.id, "stranger@example.com").error
    assert_equal :cannot_open, Letters::OpenService.call(pending_letter.id, "sender@example.com").error
  end
end
