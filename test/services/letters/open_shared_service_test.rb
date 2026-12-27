# frozen_string_literal: true

require "test_helper"

class Letters::OpenSharedServiceTest < ActiveSupport::TestCase
  test "opens delivered recipient letter, sets opened_at, and records audit log once" do
    letter = Letter.new(
      title: "Shared Gift",
      email: "sender@example.com",
      recipient_email: "recipient@example.com",
      content: "Surprise message!",
      scheduled_at: 1.day.ago,
      delivered_at: 1.day.ago,
      status: "delivered"
    )
    letter.save!(validate: false)

    assert_difference -> { AuditLog.for_action("letter.opened_by_recipient").count } => 1 do
      result = Letters::OpenSharedService.call(letter.recipient_access_token)
      assert result.success?
      assert_not_nil result.letter.opened_at
    end

    first_opened_at = letter.reload.opened_at

    assert_no_difference -> { AuditLog.for_action("letter.opened_by_recipient").count } do
      second = Letters::OpenSharedService.call(letter.recipient_access_token)
      assert second.success?
      assert_equal first_opened_at.to_i, second.letter.opened_at.to_i
    end
  end

  test "returns not_found for undelivered or invalid token" do
    pending_letter = Letter.new(
      title: "Pending Gift",
      email: "sender@example.com",
      recipient_email: "recipient@example.com",
      content: "Not yet delivered",
      scheduled_at: 1.year.from_now,
      status: "pending"
    )
    pending_letter.save!(validate: false)

    assert_equal :not_found, Letters::OpenSharedService.call(pending_letter.recipient_access_token).error
    assert_nil pending_letter.reload.opened_at
    assert_equal :not_found, Letters::OpenSharedService.call("bad-token").error
  end
end
