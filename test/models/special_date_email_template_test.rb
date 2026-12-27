# frozen_string_literal: true

require "test_helper"

class SpecialDateEmailTemplateTest < ActiveSupport::TestCase
  setup do
    @special_date = SpecialDate.create!(
      slug: "solstice-test",
      title: { "en" => "Winter Solstice", "es" => "Solsticio de Invierno" },
      description: { "en" => "Longest night", "es" => "La noche más larga" },
      letter_placeholder: { "en" => "Write for the solstice...", "es" => "Escribe para el solsticio..." },
      category: "seasonal",
      icon_svg: '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="8"/></svg>',
      default_month: 12,
      default_day: 21,
      position: 99,
      active: true
    )
  end

  test "valid template saves and normalizes locale" do
    template = @special_date.email_templates.create!(
      locale: " ES ",
      subject: "Una carta para el solsticio",
      preheader: "Abre tu carta del solsticio.",
      heading: "Llegó el solsticio",
      body: "Tu carta guardada para esta noche está lista.",
      cta_text: "Abrir carta"
    )

    assert_equal "es", template.locale
    assert template.active?
  end

  test "enforces unique locale per special_date" do
    @special_date.email_templates.create!(
      locale: "en",
      subject: "First",
      preheader: "Preheader",
      heading: "Heading",
      body: "Body",
      cta_text: "Open"
    )

    duplicate = @special_date.email_templates.build(
      locale: "EN",
      subject: "Second",
      preheader: "Preheader",
      heading: "Heading",
      body: "Body",
      cta_text: "Open"
    )

    assert_not duplicate.valid?
    assert duplicate.errors.of_kind?(:locale, :taken)
  end

  test "validates required fields and supported locale" do
    template = @special_date.email_templates.build(locale: "fr")

    assert_not template.valid?
    assert template.errors[:locale].any?
    assert template.errors[:subject].any?
    assert template.errors[:preheader].any?
    assert template.errors[:heading].any?
    assert template.errors[:body].any?
    assert template.errors[:cta_text].any?
  end

  test "destroying special_date cascades to email_templates" do
    @special_date.email_templates.create!(
      locale: "en",
      subject: "Solstice",
      preheader: "Preheader",
      heading: "Heading",
      body: "Body",
      cta_text: "Open"
    )

    assert_difference -> { SpecialDateEmailTemplate.count }, -1 do
      @special_date.destroy!
    end
  end
end
