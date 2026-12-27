require "test_helper"

class LetterTest < ActiveSupport::TestCase
  test "valid letter" do
    letter = Letter.new(
      title: "Test",
      email: "test@example.com",
      content: "Hello",
      scheduled_at: 1.year.from_now,
      timezone: "America/Bogota",
      status: "pending"
    )
    assert letter.valid?
  end

  test "invalid without title" do
    letter = Letter.new(email: "test@example.com", content: "Hello", scheduled_at: 1.year.from_now, status: "pending")
    assert_not letter.valid?
    assert letter.errors[:title].any?
  end

  test "invalid without email" do
    letter = Letter.new(title: "Test", content: "Hello", scheduled_at: 1.year.from_now, status: "pending")
    assert_not letter.valid?
    assert letter.errors[:email].any?
  end

  test "pending? returns true for pending status" do
    letter = Letter.new(status: "pending")
    assert letter.pending?
  end

  test "queued? returns true for queued status" do
    letter = Letter.new(status: "queued")
    assert letter.queued?
  end

  test "delivered? returns true for delivered status" do
    letter = Letter.new(status: "delivered")
    assert letter.delivered?
  end

  test "failed? returns true for failed status" do
    letter = Letter.new(status: "failed")
    assert letter.failed?
  end

  test "countdown_seconds returns 0 for delivered letter" do
    letter = Letter.new(status: "delivered", scheduled_at: 1.year.from_now)
    assert_equal 0, letter.countdown_seconds
  end

  test "countdown_seconds returns positive value for pending letter" do
    letter = Letter.new(status: "pending", scheduled_at: 1.day.from_now)
    assert letter.countdown_seconds > 0
  end

  test "invalid when scheduled_at is in the past or fewer than 3 days on create" do
    letter = Letter.new(
      title: "Test",
      email: "test@example.com",
      content: "Hello",
      scheduled_at: 1.day.ago,
      status: "pending"
    )
    assert_not letter.valid?
    assert letter.errors[:scheduled_at].any?

    letter_two_days = Letter.new(
      title: "Test",
      email: "test@example.com",
      content: "Hello",
      scheduled_at: 2.days.from_now,
      status: "pending"
    )
    assert_not letter_two_days.valid?
    assert letter_two_days.errors[:scheduled_at].any?

    letter_three_days = Letter.new(
      title: "Test",
      email: "test@example.com",
      content: "Hello",
      scheduled_at: 3.days.from_now,
      status: "pending"
    )
    assert letter_three_days.valid?
  end

  test "invalid with bad IANA timezone" do
    letter = Letter.new(
      title: "Test",
      email: "test@example.com",
      content: "Hello",
      scheduled_at: 1.year.from_now,
      timezone: "Invalid/Timezone",
      status: "pending"
    )
    assert_not letter.valid?
    assert letter.errors[:timezone].any?
  end

  test "local_scheduled_at converts UTC scheduled_at to target timezone" do
    utc_time = Time.utc(2027, 5, 20, 15, 0, 0)
    letter = Letter.new(
      scheduled_at: utc_time,
      timezone: "America/Bogota"
    )

    local_time = letter.local_scheduled_at
    assert_equal "America/Bogota", local_time.time_zone.name
    assert_equal 10, local_time.hour # UTC 15:00 is 10:00 in Bogota (-5)
  end

  test "defaults language to current I18n.locale" do
    I18n.with_locale(:es) do
      letter = Letter.new
      assert_equal "es", letter.language
    end
  end

  test "invalid with unsupported language" do
    letter = Letter.new(
      title: "Test",
      email: "test@example.com",
      content: "Hello",
      scheduled_at: 1.year.from_now,
      status: "pending",
      language: "fr"
    )
    assert_not letter.valid?
    assert letter.errors[:language].any?
  end

  test "archived? returns true for archived status" do
    letter = Letter.new(status: "archived")
    assert letter.archived?
  end

  test "countdown_seconds returns 0 for archived letter" do
    letter = Letter.new(status: "archived", scheduled_at: 1.year.from_now)
    assert_equal 0, letter.countdown_seconds
  end

  test "active and archived scopes filter correctly" do
    active_letter = Letter.new(
      title: "Active",
      email: "active@example.com",
      content: "Active",
      scheduled_at: 1.year.from_now,
      status: "pending"
    )
    active_letter.save!(validate: false)

    archived_letter = Letter.new(
      title: "Archived",
      email: "archived@example.com",
      content: "Archived",
      scheduled_at: 1.year.from_now,
      status: "archived"
    )
    archived_letter.save!(validate: false)

    assert_includes Letter.active, active_letter
    assert_not_includes Letter.active, archived_letter
    assert_includes Letter.archived, archived_letter
    assert_not_includes Letter.archived, active_letter
  end

  test "delivered letter can be archived and restored to delivered, but cannot transition to pending" do
    letter = Letter.new(
      title: "Delivered Letter",
      email: "test@example.com",
      content: "Delivered",
      scheduled_at: 1.year.ago,
      delivered_at: 1.year.ago,
      status: "delivered"
    )
    letter.save!(validate: false)

    assert letter.can_archive?
    assert letter.can_transition_to?("archived")
    assert_not letter.can_transition_to?("pending")

    letter.archive!
    assert_equal "archived", letter.reload.status

    assert letter.can_restore?
    letter.restore!
    assert_equal "delivered", letter.reload.status

    letter.status = "pending"
    assert_not letter.valid?
    assert_includes letter.errors[:status], "cannot transition from 'delivered' to 'pending'"
  end

  test "archived pending letter is restored to pending" do
    letter = Letter.new(
      title: "Archived Letter",
      email: "test@example.com",
      content: "Archived",
      scheduled_at: 1.year.from_now,
      status: "archived"
    )
    letter.save!(validate: false)

    assert letter.can_restore?
    assert letter.can_transition_to?("pending")
    assert letter.can_transition_to?("delivered")
    assert_not letter.can_transition_to?("queued")

    letter.restore!
    assert_equal "pending", letter.reload.status
  end

  test "can_queue?, can_deliver?, and deliver! transitions" do
    letter = Letter.new(
      title: "Queueable Letter",
      email: "test@example.com",
      content: "Queued",
      scheduled_at: 1.year.from_now,
      status: "pending"
    )
    letter.save!(validate: false)

    assert letter.can_queue?
    assert letter.can_deliver?

    letter.deliver!
    assert_equal "delivered", letter.reload.status
    assert_not_nil letter.delivered_at

    assert_raises(LetterStateMachine::InvalidTransitionError) do
      letter.deliver!
    end
  end
  test "can_delete? returns true only when letter is archived" do
    assert Letter.new(status: "archived").can_delete?
    assert_not Letter.new(status: "pending").can_delete?
    assert_not Letter.new(status: "queued").can_delete?
    assert_not Letter.new(status: "delivered").can_delete?
    assert_not Letter.new(status: "failed").can_delete?
  end

  test "encrypts recipient_name and sender_name at rest" do
    letter = Letter.create!(
      title: "Gift Letter",
      email: "sender@example.com",
      recipient_email: "friend@example.com",
      recipient_name: "Elena",
      sender_name: "Mateo",
      content: "Hello friend from the past!",
      scheduled_at: 1.year.from_now,
      status: "pending"
    )

    raw_recipient = ActiveRecord::Base.connection.select_value(
      "SELECT recipient_name FROM letters WHERE id = #{letter.id.to_i}"
    )
    raw_sender = ActiveRecord::Base.connection.select_value(
      "SELECT sender_name FROM letters WHERE id = #{letter.id.to_i}"
    )

    assert_not_equal "Elena", raw_recipient
    assert_not_equal "Mateo", raw_sender
    assert_equal "Elena", letter.reload.recipient_name
    assert_equal "Mateo", letter.reload.sender_name
  end

  test "normalizes recipient_email and collapses blank or self email to nil" do
    letter = Letter.new(
      title: "Self collapse",
      email: "USER@Example.com",
      recipient_email: "  user@example.com  ",
      content: "Hello",
      scheduled_at: 1.year.from_now,
      status: "pending"
    )
    assert letter.valid?
    assert_nil letter.recipient_email
    assert letter.for_self?
    assert_not letter.to_other_recipient?
    assert_equal "user@example.com", letter.delivery_email

    blank_letter = Letter.new(
      title: "Blank recipient",
      email: "user@example.com",
      recipient_email: "   ",
      content: "Hello",
      scheduled_at: 1.year.from_now,
      status: "pending"
    )
    assert blank_letter.valid?
    assert_nil blank_letter.recipient_email
    assert blank_letter.for_self?
  end

  test "validates recipient_email format and optional recipient_name and sender_name lengths" do
    letter = Letter.new(
      title: "Recipient Validation",
      email: "sender@example.com",
      recipient_email: "invalid-email",
      recipient_name: "A" * 81,
      sender_name: "B" * 81,
      content: "Hello",
      scheduled_at: 1.year.from_now,
      status: "pending"
    )
    assert_not letter.valid?
    assert letter.errors[:recipient_email].any?
    assert letter.errors[:recipient_name].any?
    assert letter.errors[:sender_name].any?

    valid_anonymous = Letter.new(
      title: "Anonymous Recipient Letter",
      email: "sender@example.com",
      recipient_email: "Friend@Example.com ",
      recipient_name: "",
      sender_name: "",
      content: "Hello",
      scheduled_at: 1.year.from_now,
      status: "pending"
    )
    assert valid_anonymous.valid?
    assert_equal "friend@example.com", valid_anonymous.recipient_email
    assert valid_anonymous.to_other_recipient?
    assert_not valid_anonymous.for_self?
    assert_equal "friend@example.com", valid_anonymous.delivery_email
  end

  test "recipient_access_token signs and resolves with recipient_access purpose" do
    letter = Letter.create!(
      title: "Signed Token Letter",
      email: "sender@example.com",
      recipient_email: "friend@example.com",
      content: "Hello friend!",
      scheduled_at: 1.year.from_now,
      status: "pending"
    )

    token = letter.recipient_access_token
    assert_equal letter, Letter.find_signed(token, purpose: :recipient_access)
    assert_nil Letter.find_signed(token)
  end

  test "recipient scopes filter self, sent_to_others, authored_by, and received_by strictly delivered" do
    self_letter = Letter.new(
      title: "Self",
      email: "alice@example.com",
      content: "Self content",
      scheduled_at: 1.year.from_now,
      status: "pending"
    )
    self_letter.save!(validate: false)

    sent_pending = Letter.new(
      title: "Pending Gift",
      email: "alice@example.com",
      recipient_email: "bob@example.com",
      content: "Pending gift",
      scheduled_at: 1.year.from_now,
      status: "pending"
    )
    sent_pending.save!(validate: false)

    sent_archived = Letter.new(
      title: "Archived Gift",
      email: "alice@example.com",
      recipient_email: "bob@example.com",
      content: "Archived gift",
      scheduled_at: 1.year.from_now,
      status: "archived"
    )
    sent_archived.save!(validate: false)

    sent_delivered = Letter.new(
      title: "Delivered Gift",
      email: "alice@example.com",
      recipient_email: "bob@example.com",
      content: "Delivered gift",
      scheduled_at: 1.day.ago,
      delivered_at: 1.day.ago,
      status: "delivered"
    )
    sent_delivered.save!(validate: false)

    assert_includes Letter.for_self, self_letter
    assert_not_includes Letter.for_self, sent_delivered
    assert_includes Letter.sent_to_others, sent_delivered
    assert_not_includes Letter.sent_to_others, self_letter

    assert_includes Letter.authored_by("ALICE@example.com"), self_letter
    assert_includes Letter.authored_by("alice@example.com"), sent_delivered

    received = Letter.received_by("BOB@example.com")
    assert_includes received, sent_delivered
    assert_not_includes received, sent_pending
    assert_not_includes received, sent_archived
    assert_not_includes received, self_letter
  end
end
