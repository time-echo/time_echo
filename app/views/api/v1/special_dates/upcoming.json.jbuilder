# frozen_string_literal: true

json.key_format! ->(key) { key.to_s }

json.data @entries do |entry|
  json.partial! "api/v1/special_dates/special_date",
    special_date: entry.special_date,
    locale: @locale,
    occurrence_date: entry.occurrence_date,
    days_until: entry.days_until,
    include_questions: false
end

json.meta do
  json.locale @locale.to_s
  json.country @country
  json.limit @limit
end
