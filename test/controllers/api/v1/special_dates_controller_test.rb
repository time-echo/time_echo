# frozen_string_literal: true

require "test_helper"

module Api
  module V1
    class SpecialDatesControllerTest < ActionDispatch::IntegrationTest
      VALID_SVG = '<svg viewBox="0 0 24 24" fill="none"><circle cx="12" cy="12" r="8"/></svg>'

      setup do
        @christmas = SpecialDate.create!(
          slug: "christmas-spec",
          title: { "en" => "Christmas", "es" => "Navidad" },
          description: { "en" => "Warm holiday reflection.", "es" => "Reflexión navideña." },
          letter_placeholder: { "en" => "Dear future self, this Christmas...", "es" => "Querido yo del futuro, esta Navidad..." },
          category: "celebration",
          icon_svg: VALID_SVG,
          default_month: 12,
          default_day: 24,
          position: 1,
          active: true
        )
        @christmas.questions.create!([
          {
            slug: "table-guests",
            question: { "en" => "Who is at your table?", "es" => "¿Quién está en tu mesa?" },
            question_type: "text",
            position: 1
          },
          {
            slug: "season-mood",
            question: { "en" => "How does it feel?", "es" => "¿Cómo se siente?" },
            question_type: "radio",
            options: [
              { "value" => "warm", "label" => { "en" => "Warm", "es" => "Cálida" } },
              { "value" => "quiet", "label" => { "en" => "Quiet", "es" => "Tranquila" } }
            ],
            position: 2
          },
          {
            slug: "warmth-scale",
            question: { "en" => "How connected do you feel?", "es" => "¿Qué tan conectado te sientes?" },
            question_type: "scale",
            config: { "min" => 1, "max" => 5 },
            position: 3
          }
        ])

        @anniversary = SpecialDate.create!(
          slug: "anniversary-spec",
          title: { "en" => "Anniversary", "es" => "Aniversario" },
          description: { "en" => "Any day milestone.", "es" => "Hito cualquier día." },
          letter_placeholder: { "en" => "Dear future self, on this anniversary...", "es" => "Querido yo del futuro, en este aniversario..." },
          category: "milestone",
          icon_svg: VALID_SVG,
          default_month: nil,
          default_day: nil,
          position: 2,
          active: true
        )
      end

      test "GET /api/v1/special_dates/upcoming returns special dates ordered by position" do
        @anniversary.update!(position: 0)

        get "/api/v1/special_dates/upcoming", params: { locale: "es" }
        assert_response :ok

        body = response.parsed_body
        slugs = body["data"].map { |d| d["slug"] }
        assert_includes slugs, "christmas-spec"
        assert_includes slugs, "anniversary-spec"
        assert_operator slugs.index("anniversary-spec"), :<, slugs.index("christmas-spec")

        christmas_entry = body["data"].find { |d| d["slug"] == "christmas-spec" }
        assert_equal "Navidad", christmas_entry["title"]
        assert_equal 12, christmas_entry["defaultMonth"]
        assert_equal 24, christmas_entry["defaultDay"]
        assert_equal VALID_SVG, christmas_entry["iconSvg"]
        assert_not_nil christmas_entry["occurrenceDate"]

        anniversary_entry = body["data"].find { |d| d["slug"] == "anniversary-spec" }
        assert_nil anniversary_entry["defaultMonth"]
        assert_nil anniversary_entry["defaultDay"]
        assert_nil anniversary_entry["occurrenceDate"]
        assert_nil anniversary_entry["daysUntil"]
      end

      test "GET /api/v1/special_dates/:slug returns full detail with ordered questions" do
        get "/api/v1/special_dates/christmas-spec", params: { locale: "en" }
        assert_response :ok

        data = response.parsed_body["data"]
        assert_equal "Christmas", data["title"]
        assert_equal "Dear future self, this Christmas...", data["letterPlaceholder"]
        assert_equal 3, data["questions"].size
        assert_equal %w[table-guests season-mood warmth-scale], data["questions"].map { |q| q["slug"] }
      end

      test "GET /api/v1/special_dates/:slug returns 404 for unknown slug" do
        get "/api/v1/special_dates/does-not-exist"
        assert_response :not_found
      end

      test "POST /api/v1/letters persists special_date and encrypted question answers" do
        post "/api/v1/letters", params: {
          letter: {
            title: "Christmas",
            email: "special.writer@example.com",
            content: "Dear future self, writing this letter on Christmas Eve with at least eighty characters and ten real words to remember this quiet evening.",
            scheduled_at: 1.year.from_now.to_date.iso8601,
            timezone: "UTC",
            language: "en",
            special_date_slug: "christmas-spec",
            question_answers_attributes: [
              { question_slug: "table-guests", value: "Mom and Sofia" },
              { question_slug: "season-mood", value: "warm" },
              { question_slug: "warmth-scale", value: 5 }
            ]
          }
        }, as: :json

        assert_response :created
        data = response.parsed_body["data"]
        assert_equal "christmas-spec", data["specialDate"]["slug"]
        assert_equal VALID_SVG, data["specialDate"]["iconSvg"]
        assert_equal 3, data["questionAnswers"].size
        assert_equal({ "text" => "Mom and Sofia" }, data["questionAnswers"][0]["answer"])
        assert_equal({ "value" => "warm", "label" => "Warm" }, data["questionAnswers"][1]["answer"])
        assert_equal(5, data["questionAnswers"][2]["answer"]["value"])
      end

      test "POST /api/v1/letters does not persist unanswered scale question when not submitted" do
        post "/api/v1/letters", params: {
          letter: {
            title: "Christmas",
            email: "special.default.scale@example.com",
            content: "Dear future self, writing this letter on Christmas Eve with at least eighty characters and ten real words to remember this quiet evening.",
            scheduled_at: 1.year.from_now.to_date.iso8601,
            timezone: "UTC",
            language: "en",
            special_date_slug: "christmas-spec",
            question_answers_attributes: [
              { question_slug: "table-guests", value: "Mom and Sofia" }
            ]
          }
        }, as: :json

        assert_response :created
        data = response.parsed_body["data"]
        assert_equal 1, data["questionAnswers"].size
        scale_answer = data["questionAnswers"].find { |a| a["questionSlug"] == "warmth-scale" }
        assert_nil scale_answer
      end

      test "POST /api/v1/letters rejects invalid radio option with 422" do
        post "/api/v1/letters", params: {
          letter: {
            title: "Christmas",
            email: "special.invalid@example.com",
            content: "Dear future self, writing this letter on Christmas Eve with at least eighty characters and ten real words to remember this quiet evening.",
            scheduled_at: 1.year.from_now.to_date.iso8601,
            timezone: "UTC",
            language: "en",
            special_date_slug: "christmas-spec",
            question_answers_attributes: [
              { question_slug: "season-mood", value: "nonexistent-option" }
            ]
          }
        }, as: :json

        assert_response :unprocessable_entity
      end
    end
  end
end
