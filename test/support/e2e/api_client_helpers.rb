# frozen_string_literal: true

module E2e
  module ApiClientHelpers
    def auth_headers(token, locale: nil, extra: {})
      headers = { "Authorization" => "Bearer #{token}" }
      headers["X-Locale"] = locale.to_s if locale.present?
      headers.merge(extra)
    end

    def api_get(path, token: nil, locale: nil, headers: {}, params: nil)
      get_headers = build_e2e_headers(token:, locale:, headers: { "Accept" => "application/json" }.merge(headers))
      get path, params: params, headers: get_headers
    end

    def api_post(path, params: {}, token: nil, locale: nil, headers: {})
      post path, params: params, headers: build_e2e_headers(token:, locale:, headers:), as: :json
    end

    def api_patch(path, params: {}, token: nil, locale: nil, headers: {})
      patch path, params: params, headers: build_e2e_headers(token:, locale:, headers:), as: :json
    end

    def api_delete(path, params: {}, token: nil, locale: nil, headers: {})
      delete path, params: params, headers: build_e2e_headers(token:, locale:, headers:), as: :json
    end

    def register_user(email:, password: "secure-password-123", locale: nil)
      api_post(
        "/api/v1/registrations",
        params: {
          email: email,
          password: password,
          password_confirmation: password
        },
        locale: locale
      )
      body = assert_resource_response(expected_status: :created)
      {
        email: body.dig("data", "email"),
        token: body.dig("data", "token"),
        data: body["data"]
      }
    end

    def login_user(email:, password: "secure-password-123", locale: nil)
      api_post(
        "/api/v1/sessions",
        params: { email: email, password: password },
        locale: locale
      )
      body = assert_resource_response(expected_status: :created)
      {
        email: body.dig("data", "email"),
        token: body.dig("data", "token"),
        data: body["data"]
      }
    end

    def logout_user(token:, locale: nil)
      api_delete("/api/v1/sessions", token: token, locale: locale)
      assert_response :no_content
    end

    def create_letter(token:, email:, attributes: {}, locale: nil)
      letter_params = default_letter_attributes(email).deep_merge(attributes)
      api_post("/api/v1/letters", params: { letter: letter_params }, token: token, locale: locale)
      assert_resource_response(expected_status: :created)["data"]
    end

    def reset_client_session!
      reset!
    end

    private

    def build_e2e_headers(token:, locale:, headers:)
      merged = {}
      merged["Authorization"] = "Bearer #{token}" if token.present?
      merged["X-Locale"] = locale.to_s if locale.present?
      merged.merge(headers)
    end

    def default_letter_attributes(email)
      {
        title: "E2E Time Capsule Letter",
        email: email,
        content: "Writing this end-to-end test letter to verify the complete TimeEcho API lifecycle.",
        scheduled_at: 1.year.from_now.iso8601,
        language: "en",
        timezone: "America/Bogota",
        emotional_snapshot_attributes: {
          happiness_level: 8,
          anxiety_level: 2,
          motivation_level: 9
        },
        predictions_attributes: [
          { category: "career", prediction: "Shipping reliable end-to-end tests" }
        ]
      }
    end
  end
end
