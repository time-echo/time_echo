# frozen_string_literal: true

json.key_format! ->(key) { key.to_s }

json.data do
  json.partial! "api/v1/special_dates/special_date",
    special_date: @special_date,
    locale: @locale,
    occurrence_date: @occurrence[:date],
    days_until: @occurrence[:days_until],
    include_questions: true
end

json.meta do
  json.locale @locale.to_s
  json.country @country
  json.year @year
end
