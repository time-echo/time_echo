# frozen_string_literal: true

module Api
  module V1
    class SpecialDatesController < BaseController
      def index
        @locale = I18n.locale
        @country = params[:country].to_s.strip.upcase.presence
        @year = parsed_year

        scope = SpecialDate.active
          .includes(:questions)
          .for_country(@country)
          .by_category(params[:category])
          .search_by_text(params[:q] || params[:query])
          .ordered

        filter_cache_key = [
          @country, params[:category], params[:q] || params[:query],
          @year, params[:page], params[:per_page] || params[:perPage]
        ].compact.join(":")

        max_updated = SpecialDate.maximum(:updated_at)
        count = scope.count

        return unless stale?(etag: [ max_updated, count, @locale, filter_cache_key ], public: true)

        @special_dates = paginate(scope)
      end

      def upcoming
        @locale = I18n.locale
        @country = params[:country].to_s.strip.upcase.presence
        @limit = (params[:limit].presence || 12).to_i.clamp(1, 50)

        max_updated = SpecialDate.maximum(:updated_at)
        cache_key = [ max_updated, Date.current.iso8601, @locale, @country, params[:category], @limit ]
        return unless stale?(etag: cache_key, public: true)

        @entries = ::SpecialDates::UpcomingQuery.call(
          country_code: @country,
          category: params[:category],
          limit: @limit
        )
      end

      def show
        @locale = I18n.locale
        @country = params[:country].to_s.strip.upcase.presence
        @year = parsed_year
        @special_date = SpecialDate.active.includes(:questions).find_by(slug: params[:slug])
        raise Api::NotFoundError, "Special date not found" if @special_date.nil?

        max_question_updated = @special_date.questions.maximum(:updated_at)
        return unless stale?(etag: [ @special_date.updated_at, max_question_updated, Date.current.iso8601, @locale, @year ], public: true)

        @occurrence = ::SpecialDates::OccurrenceCalculator.next_occurrence(
          default_month: @special_date.default_month,
          default_day: @special_date.default_day
        )
        @questions = @special_date.questions.select(&:active?).sort_by { |q| [ q.position, q.id ] }
      end

      private

      def parsed_year
        y = params[:year].presence&.to_i
        (y && y.between?(1970, 2200)) ? y : Date.current.year
      end
    end
  end
end
