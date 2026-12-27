# frozen_string_literal: true

require "test_helper"

class Api::V1::SharedLettersControllerTest < ActionDispatch::IntegrationTest
  setup do
    @delivered_gift = Letter.new(
      title: "A Surprise From Afar",
      email: "private.sender@example.com",
      recipient_email: "private.recipient@example.com",
      recipient_name: "Elena",
      sender_name: "Mateo",
      content: "Dear Elena, you are deeply appreciated and I hope today brings you peace.",
      scheduled_at: 1.day.ago,
      delivered_at: 1.day.ago,
      status: "delivered",
      language: "en",
      timezone: "UTC"
    )
    @delivered_gift.save!(validate: false)
    @token = @delivered_gift.recipient_access_token
  end

  test "GET /api/v1/shared_letters/:token returns recipient-safe payload without content or raw emails while unopened" do
    get "/api/v1/shared_letters/#{@token}"
    data = assert_resource_response(expected_status: :ok)["data"]

    assert_equal "TE-#{@delivered_gift.id.to_s.rjust(5, '0')}", data["docketNumber"]
    assert_equal "A Surprise From Afar", data["title"]
    assert_nil data["content"]
    assert_equal "Mateo", data["senderName"]
    assert_equal "Elena", data["recipientName"]
    assert_equal false, data["isWaxBroken"]
    assert_nil data["openedAt"]
    assert_equal [], data["questionAnswers"]

    assert_not data.key?("email")
    assert_not data.key?("recipientEmail")
    refute_includes response.body, "private.sender@example.com"
    refute_includes response.body, "private.recipient@example.com"
    refute_includes response.body, "deeply appreciated"
  end

  test "POST /api/v1/shared_letters/:token/open breaks wax seal, sets openedAt, and reveals content without raw emails" do
    post "/api/v1/shared_letters/#{@token}/open"
    data = assert_resource_response(expected_status: :ok)["data"]

    assert_equal true, data["isWaxBroken"]
    assert_not_nil data["openedAt"]
    assert_equal @delivered_gift.content, data["content"]
    assert_not data.key?("email")
    assert_not data.key?("recipientEmail")
    refute_includes response.body, "private.sender@example.com"
    refute_includes response.body, "private.recipient@example.com"

    get "/api/v1/shared_letters/#{@token}"
    reloaded_data = assert_resource_response(expected_status: :ok)["data"]
    assert_equal @delivered_gift.content, reloaded_data["content"]
    assert_equal true, reloaded_data["isWaxBroken"]
  end

  test "GET and POST /api/v1/shared_letters/:token return 404 for pending, self, or invalid token" do
    pending_gift = Letter.new(
      title: "Still Sealed",
      email: "sender@example.com",
      recipient_email: "recipient@example.com",
      content: "Too early",
      scheduled_at: 1.year.from_now,
      status: "pending"
    )
    pending_gift.save!(validate: false)

    get "/api/v1/shared_letters/#{pending_gift.recipient_access_token}"
    assert_error_response(expected_status: :not_found, expected_code: "not_found")

    post "/api/v1/shared_letters/#{pending_gift.recipient_access_token}/open"
    assert_error_response(expected_status: :not_found, expected_code: "not_found")

    get "/api/v1/shared_letters/invalid-token"
    assert_error_response(expected_status: :not_found, expected_code: "not_found")

    post "/api/v1/shared_letters/invalid-token/open"
    assert_error_response(expected_status: :not_found, expected_code: "not_found")
  end

  test "Rack::Attack configures shared_letters/ip throttle at 60 requests per minute" do
    throttle = Rack::Attack.throttles["shared_letters/ip"]
    assert_not_nil throttle
    assert_equal 60, throttle.limit
    assert_equal 1.minute, throttle.period
  end
end
