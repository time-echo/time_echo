# frozen_string_literal: true

require "test_helper"

class MailerSvgHelperTest < ActionView::TestCase
  include MailerSvgHelper

  test "renders sanitized SVG with explicit dimensions and replaced currentColor" do
    raw = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" stroke="currentColor"><circle cx="24" cy="24" r="10"/></svg>'
    rendered = render_email_svg(raw, size: 42, stroke_color: "#2C485E")

    assert rendered.html_safe?
    assert_includes rendered, 'width="42"'
    assert_includes rendered, 'height="42"'
    assert_includes rendered, 'stroke="#2C485E"'
    assert_includes rendered, 'viewBox="0 0 48 48"'
    refute_includes rendered, "currentColor"
  end

  test "rejects forbidden SVG payloads and non-svg markup" do
    assert_nil render_email_svg("<svg><script>alert(1)</script></svg>")
    assert_nil render_email_svg('<svg onload="alert(1)"><circle cx="5" cy="5" r="5"/></svg>')
    assert_nil render_email_svg("<div>not an svg</div>")
    assert_nil render_email_svg("")
  end

  test "render_email_stamp renders frontend-styled perforated stamp with category palette and label" do
    category = StampCategory.create!(
      slug: "small-things",
      name: { "en" => "Small Things", "es" => "Pequeñas cosas" },
      position: 1,
      active: true
    )
    stamp = category.stamps.create!(
      slug: "helper-coffee-test",
      name: { "en" => "Morning Coffee", "es" => "Café de mañana" },
      svg_content: '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" stroke="currentColor"><circle cx="24" cy="24" r="10"/></svg>',
      position: 1,
      active: true
    )

    rendered = render_email_stamp(stamp, locale: :en)
    assert rendered.html_safe?
    assert_includes rendered, "TIME ECHO"
    assert_includes rendered, "POST"
    assert_includes rendered, "MORNING COFFEE"
    assert_includes rendered, "#8C4A2F"
    assert_includes rendered, "#6B3722"
    refute_includes rendered, "currentColor"
  end
end
