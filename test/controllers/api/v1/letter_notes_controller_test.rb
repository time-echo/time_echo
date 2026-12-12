# frozen_string_literal: true

require "test_helper"

module Api
  module V1
    class LetterNotesControllerTest < ActionDispatch::IntegrationTest
      setup do
        @owner_email = "note.owner@example.com"
        @other_email = "other.user@example.com"
        @session_token = SessionToken.create!(email: @owner_email, token: SecureRandom.hex(24), expires_at: 1.day.from_now)
        @auth_headers = { "Authorization" => "Bearer #{@session_token.token}" }

        @delivered_letter = Letter.new(
          title: "Delivered Capsule",
          content: "Dear future self, this is a delivered letter with plenty of words so we can reflect on it today.",
          email: @owner_email,
          status: "delivered",
          scheduled_at: 1.day.ago,
          delivered_at: 1.day.ago,
          timezone: "UTC",
          language: "en"
        )
        @delivered_letter.save!(validate: false)

        @pending_letter = Letter.create!(
          title: "Pending Capsule",
          content: "Dear future self, this is still sealed in transit and should not accept a reflection note yet.",
          email: @owner_email,
          status: "pending",
          scheduled_at: 1.year.from_now,
          timezone: "UTC",
          language: "en"
        )
      end

      test "PATCH /api/v1/letters/:id/note saves, updates, and clears encrypted note_from_today" do
        patch "/api/v1/letters/#{@delivered_letter.id}/note",
              params: { note_from_today: "Reading this made me smile—I kept that promise." },
              headers: @auth_headers,
              as: :json

        assert_response :ok
        data = response.parsed_body["data"]
        assert_equal "Reading this made me smile—I kept that promise.", data["noteFromToday"]
        assert_not_nil data["noteFromTodayUpdatedAt"]

        # Verify encrypted at rest in PostgreSQL
        raw_ciphertext = ActiveRecord::Base.connection.select_value(
          "SELECT note_from_today FROM letters WHERE id = #{@delivered_letter.id.to_i}"
        )
        assert_not_equal "Reading this made me smile—I kept that promise.", raw_ciphertext

        # Clear note
        patch "/api/v1/letters/#{@delivered_letter.id}/note",
              params: { note_from_today: "   " },
              headers: @auth_headers,
              as: :json

        assert_response :ok
        cleared = response.parsed_body["data"]
        assert_nil cleared["noteFromToday"]
        assert_nil cleared["noteFromTodayUpdatedAt"]
      end

      test "PATCH /api/v1/letters/:id/note rejects pending letters with 422" do
        patch "/api/v1/letters/#{@pending_letter.id}/note",
              params: { note_from_today: "Too early!" },
              headers: @auth_headers,
              as: :json

        assert_response :unprocessable_entity
      end

      test "PATCH /api/v1/letters/:id/note returns 404 for non-owner" do
        other_token = SessionToken.create!(email: @other_email, token: SecureRandom.hex(24), expires_at: 1.day.from_now)
        patch "/api/v1/letters/#{@delivered_letter.id}/note",
              params: { note_from_today: "Unauthorized edit" },
              headers: { "Authorization" => "Bearer #{other_token.token}" },
              as: :json

        assert_response :not_found
      end
    end
  end
end
