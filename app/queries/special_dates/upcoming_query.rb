# frozen_string_literal: true

module SpecialDates
  class UpcomingQuery
    Entry = Data.define(:special_date, :occurrence_date, :days_until)

    def self.call(country_code: nil, category: nil, limit: 12, from_date: Date.current)
      new(country_code: country_code, category: category, limit: limit, from_date: from_date).call
    end

    def initialize(country_code: nil, category: nil, limit: 12, from_date: Date.current)
      @country_code = country_code
      @category = category
      @limit = limit
      @from_date = from_date
    end

    def call
      scope = SpecialDate.active
        .includes(:questions)
        .for_country(@country_code)
        .by_category(@category)
        .ordered

      entries = scope.map do |sd|
        occ = OccurrenceCalculator.next_occurrence(
          default_month: sd.default_month,
          default_day: sd.default_day,
          from_date: @from_date
        )
        Entry.new(
          special_date: sd,
          occurrence_date: occ[:date],
          days_until: occ[:days_until]
        )
      end

      sorted = entries.sort_by do |entry|
        [
          entry.days_until.nil? ? 1 : 0,
          entry.days_until || 0,
          entry.special_date.position,
          entry.special_date.id
        ]
      end

      @limit.present? ? sorted.first(@limit.to_i) : sorted
    end
  end
end
