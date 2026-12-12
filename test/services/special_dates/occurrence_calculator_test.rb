# frozen_string_literal: true

require "test_helper"

module SpecialDates
  class OccurrenceCalculatorTest < ActiveSupport::TestCase
    test "returns nil occurrence for open date" do
      result = OccurrenceCalculator.next_occurrence(default_month: nil, default_day: nil, from_date: Date.new(2026, 6, 1))
      assert_nil result[:date]
      assert_nil result[:days_until]
      assert_equal false, result[:is_today]
    end

    test "returns same-year occurrence when date is upcoming" do
      result = OccurrenceCalculator.next_occurrence(default_month: 12, default_day: 24, from_date: Date.new(2026, 12, 10))
      assert_equal Date.new(2026, 12, 24), result[:date]
      assert_equal 14, result[:days_until]
      assert_equal false, result[:is_today]
    end

    test "rolls over to next year when date has passed" do
      result = OccurrenceCalculator.next_occurrence(default_month: 1, default_day: 1, from_date: Date.new(2026, 12, 10))
      assert_equal Date.new(2027, 1, 1), result[:date]
      assert_equal 22, result[:days_until]
    end

    test "clamps Feb 29 to Feb 28 in non-leap years" do
      date = OccurrenceCalculator.for_year(default_month: 2, default_day: 29, year: 2026)
      assert_equal Date.new(2026, 2, 28), date

      leap_date = OccurrenceCalculator.for_year(default_month: 2, default_day: 29, year: 2028)
      assert_equal Date.new(2028, 2, 29), leap_date
    end
  end
end
