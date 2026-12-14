# frozen_string_literal: true

require "test_helper"

class SpecialDateTest < ActiveSupport::TestCase
  VALID_SVG = '<svg viewBox="0 0 24 24" fill="none"><circle cx="12" cy="12" r="8"/></svg>'

  def build_valid_special_date(overrides = {})
    SpecialDate.new({
      slug: "test-occasion",
      title: { "en" => "Test Occasion", "es" => "Ocasión de Prueba" },
      description: { "en" => "A meaningful moment.", "es" => "Un momento significativo." },
      letter_placeholder: { "en" => "Dear future self...", "es" => "Querido yo del futuro..." },
      category: "milestone",
      icon_svg: VALID_SVG,
      default_month: 12,
      default_day: 24,
      position: 1,
      active: true
    }.merge(overrides))
  end

  test "valid with dated month and day" do
    sd = build_valid_special_date
    assert sd.valid?, sd.errors.full_messages.join(", ")
    assert_not sd.open_date?
  end

  test "valid as open date when both default_month and default_day are nil" do
    sd = build_valid_special_date(slug: "anniversary-test", default_month: nil, default_day: nil)
    assert sd.valid?, sd.errors.full_messages.join(", ")
    assert sd.open_date?
  end

  test "invalid when only one of default_month or default_day is set" do
    sd = build_valid_special_date(default_month: 12, default_day: nil)
    assert_not sd.valid?
    assert_includes sd.errors[:base].join, "default_month and default_day"
  end

  test "invalid when default_day exceeds days in month" do
    sd = build_valid_special_date(default_month: 2, default_day: 30)
    assert_not sd.valid?
    assert sd.errors[:default_day].any?
  end

  test "allows Feb 29" do
    sd = build_valid_special_date(default_month: 2, default_day: 29)
    assert sd.valid?
  end

  test "rejects disallowed SVG markup" do
    sd = build_valid_special_date(icon_svg: "<svg><script>alert(1)</script></svg>")
    assert_not sd.valid?
    assert sd.errors[:icon_svg].any?

    sd2 = build_valid_special_date(icon_svg: '<svg onload="alert(1)"></svg>')
    assert_not sd2.valid?
    assert sd2.errors[:icon_svg].any?

    sd3 = build_valid_special_date(icon_svg: "<div>not svg</div>")
    assert_not sd3.valid?
    assert sd3.errors[:icon_svg].any?
  end

  test "localized helpers fall back cleanly" do
    sd = build_valid_special_date
    assert_equal "Ocasión de Prueba", sd.localized_title(:es)
    assert_equal "Test Occasion", sd.localized_title(:en)
    assert_equal "Test Occasion", sd.localized_title(:fr)
    assert_equal "Querido yo del futuro...", sd.localized_letter_placeholder(:es)
  end
end
