# frozen_string_literal: true

active_prompts = special_date.prompts.select(&:active?).sort_by { |p| [ p.position, p.id ] }

json.slug special_date.slug
json.title special_date.localized_title(locale)
json.description special_date.localized_description(locale)
json.letterPlaceholder special_date.localized_letter_placeholder(locale)
json.category special_date.category
json.iconSvg special_date.icon_svg
json.countryCode special_date.country_code
json.defaultMonth special_date.default_month
json.defaultDay special_date.default_day
json.occurrenceDate occurrence_date&.iso8601
json.daysUntil days_until
json.promptsCount active_prompts.size
json.position special_date.position

if local_assigns[:include_prompts]
  json.prompts active_prompts do |prompt|
    json.partial! "api/v1/special_dates/prompt", prompt: prompt, locale: locale
  end
end
