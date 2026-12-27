# frozen_string_literal: true

require "test_helper"

class EmailTemplateResolverTest < ActiveSupport::TestCase
  setup do
    @special_date = SpecialDate.create!(
      slug: "custom-celebration",
      title: { "en" => "Custom Celebration", "es" => "Celebración Especial" },
      description: { "en" => "A dynamic special date", "es" => "Una fecha especial dinámica" },
      letter_placeholder: { "en" => "Write something...", "es" => "Escribe algo..." },
      category: "celebration",
      icon_svg: '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="8"/></svg>',
      default_month: 5,
      default_day: 15,
      position: 50,
      active: true
    )

    @en_template = @special_date.email_templates.create!(
      locale: "en",
      subject: "English Celebration Subject",
      preheader: "English preheader",
      heading: "English heading",
      body: "English body copy",
      cta_text: "Open English Letter",
      active: true
    )

    @es_template = @special_date.email_templates.create!(
      locale: "es",
      subject: "Asunto de Celebración en Español",
      preheader: "Preheader en español",
      heading: "Título en español",
      body: "Cuerpo en español",
      cta_text: "Abrir carta en español",
      active: true
    )
  end

  def build_letter(special_date: @special_date, language: "en")
    letter = Letter.new(
      title: "Test Letter",
      email: "reader@example.com",
      content: "A thoughtful letter stored in TimeEcho for a future celebration date.",
      deliver_at: 1.day.ago,
      status: "delivered",
      language: language,
      special_date: special_date
    )
    letter.save!(validate: false)
    letter
  end

  test "resolves English template for English user" do
    letter = build_letter(language: "en")
    assert_equal @en_template, EmailTemplateResolver.call(letter)
  end

  test "resolves Spanish template for Spanish user" do
    letter = build_letter(language: "es")
    assert_equal @es_template, EmailTemplateResolver.call(letter)
  end

  test "normalizes regional locale override" do
    letter = build_letter(language: "en")
    assert_equal @es_template, EmailTemplateResolver.call(letter, locale: "es-CO")
  end

  test "falls back to English template when localized template is missing" do
    @es_template.destroy!
    letter = build_letter(language: "es")

    assert_equal @en_template, EmailTemplateResolver.call(letter)
  end

  test "returns nil when both localized and English templates are missing" do
    @es_template.destroy!
    @en_template.destroy!
    letter = build_letter(language: "es")

    assert_nil EmailTemplateResolver.call(letter)
  end

  test "returns nil for regular letter without Special Date" do
    letter = build_letter(special_date: nil, language: "en")
    assert_nil EmailTemplateResolver.call(letter)
  end

  test "ignores inactive localized template and falls back to active English template" do
    @es_template.update!(active: false)
    letter = build_letter(language: "es")

    assert_equal @en_template, EmailTemplateResolver.call(letter)
  end

  test "returns nil when both localized and English templates are inactive" do
    @es_template.update!(active: false)
    @en_template.update!(active: false)
    letter = build_letter(language: "es")

    assert_nil EmailTemplateResolver.call(letter)
  end

  test "automatically resolves templates for newly created Special Date without code changes" do
    brand_new_date = SpecialDate.create!(
      slug: "autumn-equinox",
      title: { "en" => "Autumn Equinox", "es" => "Equinoccio de Otoño" },
      description: { "en" => "Season change", "es" => "Cambio de estación" },
      letter_placeholder: { "en" => "Write for autumn...", "es" => "Escribe para el otoño..." },
      category: "seasonal",
      icon_svg: '<svg viewBox="0 0 24 24"><rect x="4" y="4" width="16" height="16"/></svg>',
      default_month: 9,
      default_day: 22,
      position: 99,
      active: true
    )

    equinox_es = brand_new_date.email_templates.create!(
      locale: "es",
      subject: "Tu carta de otoño ha llegado",
      preheader: "Un recuerdo de equinoccio",
      heading: "Bienvenida al otoño",
      body: "Las hojas cambian y tu carta sellada te espera.",
      cta_text: "Leer carta de otoño",
      active: true
    )

    letter = build_letter(special_date: brand_new_date, language: "es")
    assert_equal equinox_es, EmailTemplateResolver.call(letter)
  end
end
