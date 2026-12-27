# frozen_string_literal: true

class EmailTemplateResolver
  FALLBACK_LOCALE = "en"

  def self.call(letter, locale: nil)
    new(letter, locale: locale).call
  end

  def initialize(letter, locale: nil)
    @letter = letter
    @explicit_locale = locale
  end

  def call
    return nil if @letter.nil? || @letter.special_date_id.nil?

    target_locale = resolved_locale
    locales_to_check = [ target_locale, FALLBACK_LOCALE ].compact.uniq

    templates_by_locale = SpecialDateEmailTemplate
      .active
      .where(special_date_id: @letter.special_date_id, locale: locales_to_check)
      .index_by(&:locale)

    templates_by_locale[target_locale] || templates_by_locale[FALLBACK_LOCALE]
  end

  private

  def resolved_locale
    raw = @explicit_locale.presence || @letter.language.presence || I18n.default_locale.to_s
    raw.to_s.strip.downcase.split(/[-_]/).first
  end
end
