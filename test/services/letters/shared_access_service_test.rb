# frozen_string_literal: true

require "test_helper"

class Letters::SharedAccessServiceTest < ActiveSupport::TestCase
  test "returns delivered recipient letter for valid signed token" do
    letter = Letter.new(
      title: "Shared Gift",
      email: "sender@example.com",
      recipient_email: "recipient@example.com",
      recipient_name: "Elena",
      sender_name: "Mateo",
      content: "Dear Elena, happy anniversary!",
      scheduled_at: 1.day.ago,
      delivered_at: 1.day.ago,
      status: "delivered"
    )
    letter.save!(validate: false)

    result = Letters::SharedAccessService.call(letter.recipient_access_token)
    assert result.success?
    assert_equal letter, result.letter
    assert_not_nil result.letter.reload.opened_at
  end

  test "returns not_found for pending, self, blank, or invalid tokens" do
    pending_letter = Letter.new(
      title: "Pending Gift",
      email: "sender@example.com",
      recipient_email: "recipient@example.com",
      content: "Still sealed",
      scheduled_at: 1.year.from_now,
      status: "pending"
    )
    pending_letter.save!(validate: false)

    self_letter = Letter.new(
      title: "Self Delivered",
      email: "sender@example.com",
      content: "Self content",
      scheduled_at: 1.day.ago,
      delivered_at: 1.day.ago,
      status: "delivered"
    )
    self_letter.save!(validate: false)

    assert_equal :not_found, Letters::SharedAccessService.call(pending_letter.recipient_access_token).error
    assert_equal :not_found, Letters::SharedAccessService.call(self_letter.recipient_access_token).error
    assert_equal :not_found, Letters::SharedAccessService.call(nil).error
    assert_equal :not_found, Letters::SharedAccessService.call("tampered-token").error
  end
end
