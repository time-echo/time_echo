# frozen_string_literal: true

json.key_format! ->(key) { key.to_s }

json.data @special_dates do |sd|
  occ = SpecialDates::OccurrenceCalculator.next_occurrence(
    default_month: sd.default_month,
    default_day: sd.default_day
  )
  json.partial! "api/v1/special_dates/special_date",
    special_date: sd,
    locale: @locale,
    occurrence_date: occ[:date],
    days_until: occ[:days_until],
    include_questions: false
end

json.meta do
  json.locale @locale.to_s
  json.country @country
  json.year @year
  if @pagy
    json.partial! "api/v1/shared/pagination", pagy: @pagy
  end
end
