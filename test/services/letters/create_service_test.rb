require "test_helper"

class Letters::CreateServiceTest < ActiveSupport::TestCase
  include ActionMailer::TestHelper

  setup do
    @valid_params = {
      title: "My Future Self",
      email: "author@example.com",
      content: "Hello future me! I am writing this letter to document where I stand today and my goals.",
      deliver_at: 1.year.from_now,
      happiness_level: 8,
      anxiety_level: 2,
      motivation_level: 9,
      prediction_city: "Madrid"
    }
  end

  test "creates a letter and sends stamped confirmation email" do
    assert_enqueued_emails 1 do
      result = Letters::CreateService.call(
        params: @valid_params,
        current_user_email: nil
      )
      assert result.success?
      assert_equal "author@example.com", result.letter.email
    end
  end

  test "creates a letter for signed-in user and sends stamped confirmation" do
    assert_enqueued_emails 1 do
      result = Letters::CreateService.call(
        params: @valid_params,
        current_user_email: "signed_in@example.com"
      )
      assert result.success?
      assert_equal "signed_in@example.com", result.letter.email
    end
  end

  test "returns failure when params are invalid" do
    invalid_params = @valid_params.merge(title: "")
    result = Letters::CreateService.call(
      params: invalid_params,
      current_user_email: "signed_in@example.com"
    )
    assert_not result.success?
    assert result.errors.added?(:title, :blank)
  end

  test "rejects unauthenticated recipient letters with unauthorized" do
    result = Letters::CreateService.call(
      params: @valid_params.merge(recipient_email: "friend@example.com", recipient_name: "Elena"),
      current_user_email: nil
    )

    assert_not result.success?
    assert_equal :unauthorized, result.error
  end

  test "rejects recipient letters from unverified password-registered users" do
    User.create!(
      email: "unverified@example.com",
      password: "Password1234!",
      password_confirmation: "Password1234!",
      email_verified_at: nil
    )

    result = Letters::CreateService.call(
      params: @valid_params.merge(recipient_email: "friend@example.com"),
      current_user_email: "unverified@example.com"
    )

    assert_not result.success?
    assert_equal :unverified_email, result.error
  end

  test "creates recipient letter for verified user, strips reflection fields, and emails sender only" do
    User.create!(
      email: "verified@example.com",
      password: "Password1234!",
      password_confirmation: "Password1234!",
      email_verified_at: Time.current
    )

    assert_enqueued_emails 1 do
      result = Letters::CreateService.call(
        params: @valid_params.merge(
          recipient_email: "friend@example.com",
          recipient_name: "Elena",
          sender_name: "Mateo"
        ),
        current_user_email: "verified@example.com"
      )

      assert result.success?
      letter = result.letter
      assert_equal "verified@example.com", letter.email
      assert_equal "friend@example.com", letter.recipient_email
      assert_equal "Elena", letter.recipient_name
      assert_equal "Mateo", letter.sender_name
      assert_nil letter.emotional_snapshot
      assert_empty letter.predictions

      audit = AuditLog.for_action("letter.created").last
      assert_equal true, audit.metadata["is_recipient_letter"]
    end
  end
end
