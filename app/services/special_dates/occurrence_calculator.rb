# frozen_string_literal: true

module SpecialDates
  class OccurrenceCalculator
    def self.for_year(default_month:, default_day:, year:)
      return nil if default_month.nil? || default_day.nil?

      safe_day = (default_month == 2 && default_day == 29 && !Date.leap?(year)) ? 28 : default_day
      Date.new(year, default_month, safe_day)
    end

    def self.next_occurrence(default_month:, default_day:, from_date: Date.current)
      if default_month.nil? || default_day.nil?
        return { date: nil, days_until: nil, is_today: false }
      end

      today = from_date.to_date
      target = for_year(default_month: default_month, default_day: default_day, year: today.year)
      if target < today
        target = for_year(default_month: default_month, default_day: default_day, year: today.year + 1)
      end

      days_until = (target - today).to_i
      {
        date: target,
        days_until: days_until,
        is_today: days_until.zero?
      }
    end
  end
end
