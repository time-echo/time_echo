require "test_helper"

class Settings::EmailUpdateServiceTest < ActiveSupport::TestCase
  include ActionMailer::TestHelper
  test "request email update succeeds with valid new email" do
    assert_enqueued_emails 1 do
      result = Settings::RequestEmailUpdateService.call("new@example.com", "old@example.com")
      assert result.success?
    end
  end

  test "request email update fails with invalid email" do
    result = Settings::RequestEmailUpdateService.call("invalid-email", "old@example.com")
    assert_not result.success?
    assert_includes result.error, "introduce un correo"
  end

  test "request email update fails when new email is same as old" do
    result = Settings::RequestEmailUpdateService.call("same@example.com", "same@example.com")
    assert_not result.success?
    assert_includes result.error, "no puede ser igual"
  end

  test "confirm email update migrates authored and received letters" do
    authored = Letter.create!(
      email: "old@example.com",
      title: "Test Letter",
      content: "Archival content",
      deliver_at: 1.year.from_now
    )
    received = Letter.new(
      email: "friend@example.com",
      recipient_email: "old@example.com",
      title: "Received Gift",
      content: "Delivered gift content",
      scheduled_at: 1.day.ago,
      delivered_at: 1.day.ago,
      status: "delivered"
    )
    received.save!(validate: false)

    token = Rails.application.message_verifier(:email_update).generate(
      { old_email: "old@example.com", new_email: "new@example.com" },
      expires_in: 15.minutes
    )

    result = Settings::ConfirmEmailUpdateService.call(token)
    assert result.success?
    assert_equal "new@example.com", result.new_email

    assert_equal 0, Letter.where(email: "old@example.com").count
    assert_equal 1, Letter.where(email: "new@example.com").count
    assert_equal "new@example.com", authored.reload.email
    assert_equal "new@example.com", received.reload.recipient_email
  end

  test "confirm email update fails with blank or invalid token" do
    assert_not Settings::ConfirmEmailUpdateService.call(nil).success?
    assert_not Settings::ConfirmEmailUpdateService.call("").success?
    assert_not Settings::ConfirmEmailUpdateService.call("invalid-token").success?

    string_token = Rails.application.message_verifier(:email_update).generate("not-a-hash")
    assert_not Settings::ConfirmEmailUpdateService.call(string_token).success?

    empty_hash_token = Rails.application.message_verifier(:email_update).generate({ old_email: "" })
    assert_not Settings::ConfirmEmailUpdateService.call(empty_hash_token).success?
  end

  test "destroy account deletes letters, dependent records, session tokens, analytics events and records audit log" do
    email = "destroy_me@example.com"
    letter = Letter.create!(
      email: email,
      title: "Letter to purge",
      content: "Deep emotional retrospection that is going to be deleted.",
      deliver_at: 1.year.from_now
    )
    letter.predictions.create!(category: "city", prediction: "Madrid")
    letter.create_emotional_snapshot!(happiness_level: 7, anxiety_level: 3, motivation_level: 8)
    SessionToken.create!(email: email)
    AnalyticsEvent.create!(event_type: "letter_created", metadata: { email: email })

    assert_difference -> { Letter.where(email: email).count } => -1,
                      -> { Prediction.where(letter_id: letter.id).count } => -1,
                      -> { EmotionalSnapshot.where(letter_id: letter.id).count } => -1,
                      -> { SessionToken.where(email: email).count } => -1,
                      -> { AuditLog.for_action("letter.deleted").where(actor_email: email).count } => 1 do
      result = Settings::DestroyAccountService.call(email)
      assert result.success?
    end
  end

  test "destroy account destroys undelivered recipient letters and anonymizes already-delivered recipient letters" do
    email = "departing_sender@example.com"
    undelivered_gift = Letter.create!(
      email: email,
      recipient_email: "recipient@example.com",
      recipient_name: "Elena",
      sender_name: "Mateo",
      title: "Undelivered Gift",
      content: "This pending gift should be canceled and deleted when sender deletes their account.",
      deliver_at: 1.year.from_now
    )
    delivered_gift = Letter.new(
      email: email,
      recipient_email: "recipient@example.com",
      recipient_name: "Elena",
      sender_name: "Mateo",
      title: "Delivered Gift",
      content: "This delivered gift must remain readable for the recipient.",
      scheduled_at: 1.day.ago,
      delivered_at: 1.day.ago,
      status: "delivered"
    )
    delivered_gift.save!(validate: false)

    result = Settings::DestroyAccountService.call(email)
    assert result.success?

    assert_not Letter.exists?(undelivered_gift.id)
    assert Letter.exists?(delivered_gift.id)
    delivered_gift.reload
    assert_equal Settings::DestroyAccountService::ANONYMIZED_SENDER_EMAIL, delivered_gift.email
    assert_equal "recipient@example.com", delivered_gift.recipient_email
    assert_equal "Elena", delivered_gift.recipient_name
  end
end
