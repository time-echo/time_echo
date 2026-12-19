# frozen_string_literal: true

require "e2e_test_case"

class LetterLifecycleSmokeTest < E2eTestCase
  test "health endpoints respond with valid resource envelopes" do
    api_get "/api/v1/ping"
    ping = assert_resource_response(expected_status: :ok)
    assert_equal "ok", ping.dig("data", "status")

    api_get "/api/v1/health/liveness"
    liveness = assert_resource_response(expected_status: :ok)
    assert_equal "alive", liveness.dig("data", "status")
  end

  test "full user journey from registration through letter lifecycle and re-authentication" do
    email = "e2e_journey@example.com"
    password = "secure-e2e-password-123"

    registration = register_user(email:, password:)
    token = registration[:token]
    assert token.present?

    api_get "/api/v1/sessions/me", token: token
    me = assert_resource_response(expected_status: :ok)
    assert_equal true, me.dig("data", "authenticated")
    assert_equal email, me.dig("data", "email")

    letter = create_letter(token:, email:, attributes: { title: "Smoke Journey Capsule" })
    letter_id = letter["id"]
    assert letter_id.present?
    assert letter["docketNumber"].present?

    api_get "/api/v1/letters", token: token
    list = assert_collection_response(expected_status: :ok)
    assert_equal [ letter_id ], list["data"].map { |item| item["id"] }

    api_get "/api/v1/letters/#{letter_id}", token: token
    fetched = assert_resource_response(expected_status: :ok)
    assert_equal "Smoke Journey Capsule", fetched.dig("data", "title")

    api_post "/api/v1/letters/#{letter_id}/archive", token: token
    assert_resource_response(expected_status: :ok)

    api_get "/api/v1/letters", token: token, params: { status: "archived" }
    archived_list = assert_collection_response(expected_status: :ok)
    assert_equal [ letter_id ], archived_list["data"].map { |item| item["id"] }

    api_post "/api/v1/letters/#{letter_id}/restore", token: token
    assert_resource_response(expected_status: :ok)

    logout_user(token: token)

    api_get "/api/v1/sessions/me", token: token
    assert_error_response(expected_status: :unauthorized, expected_code: "unauthorized")

    relogin = login_user(email:, password:)
    api_get "/api/v1/letters/#{letter_id}", token: relogin[:token]
    restored = assert_resource_response(expected_status: :ok)
    assert_equal letter_id, restored.dig("data", "id")
  end

  test "authenticated user cannot access another user's letter" do
    owner = register_user(email: "e2e_owner@example.com")
    letter = create_letter(token: owner[:token], email: owner[:email])

    reset_client_session!

    intruder = register_user(email: "e2e_intruder@example.com")
    api_get "/api/v1/letters/#{letter['id']}", token: intruder[:token]
    assert_error_response(expected_status: :not_found, expected_code: "not_found")
  end
end
