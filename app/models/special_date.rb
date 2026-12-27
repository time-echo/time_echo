# frozen_string_literal: true

class SpecialDate < ApplicationRecord
  CATEGORIES = %w[celebration family seasonal cultural milestone].freeze
  DAYS_IN_MONTH = {
    1 => 31, 2 => 29, 3 => 31, 4 => 30, 5 => 31, 6 => 30,
    7 => 31, 8 => 31, 9 => 30, 10 => 31, 11 => 30, 12 => 31
  }.freeze

  has_many :questions, class_name: "SpecialDateQuestion", dependent: :destroy
  has_many :email_templates, class_name: "SpecialDateEmailTemplate", dependent: :destroy
  has_many :letters, dependent: :nullify

  normalizes :country_code, with: ->(code) { code.to_s.strip.upcase.presence }

  validates :slug, presence: true,
                   uniqueness: { case_sensitive: false },
                   format: { with: /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/, message: :invalid }
  validates :title, presence: true
  validates :description, presence: true
  validates :letter_placeholder, presence: true
  validates :category, presence: true, inclusion: { in: CATEGORIES }
  validates :icon_svg, svg_markup: true
  validates :country_code, format: { with: /\A[A-Z]{2}\z/ }, allow_nil: true
  validates :position, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :active, inclusion: { in: [ true, false ] }

  validate :validate_localized_hashes
  validate :validate_default_month_and_day

  scope :active, -> { where(active: true) }
  scope :ordered, -> { order(position: :asc, id: :asc) }
  scope :by_category, ->(cat) { cat.present? ? where(category: cat.to_s.strip.downcase) : all }
  scope :for_country, ->(code) {
    normalized = code.to_s.strip.upcase.presence
    if normalized
      where(country_code: [ nil, normalized ])
    else
      where(country_code: nil)
    end
  }
  scope :search_by_text, ->(query) {
    return all if query.blank?

    pattern = "%#{sanitize_sql_like(query.to_s.strip)}%"
    where(
      "special_dates.slug ILIKE :term OR special_dates.title->>'en' ILIKE :term OR special_dates.title->>'es' ILIKE :term OR special_dates.description->>'en' ILIKE :term OR special_dates.description->>'es' ILIKE :term",
      term: pattern
    )
  }

  def localized_title(locale = I18n.locale)
    localized_value(title, locale)
  end

  def localized_description(locale = I18n.locale)
    localized_value(description, locale)
  end

  def localized_letter_placeholder(locale = I18n.locale)
    localized_value(letter_placeholder, locale)
  end

  def open_date?
    default_month.nil? || default_day.nil?
  end

  private

  def localized_value(hash, locale)
    return "" unless hash.is_a?(Hash)

    loc = locale.to_s
    hash[loc].presence || hash["en"].presence || hash["es"].presence || hash.values.find(&:present?) || ""
  end

  def validate_localized_hashes
    %i[title description letter_placeholder].each do |attr|
      val = public_send(attr)
      unless val.is_a?(Hash) && val["en"].to_s.strip.present? && val["es"].to_s.strip.present?
        errors.add(attr, "must include non-empty 'en' and 'es' translations")
      end
    end
  end

  def validate_default_month_and_day
    return if default_month.nil? && default_day.nil?

    if default_month.nil? || default_day.nil?
      errors.add(:base, "default_month and default_day must both be set or both be nil")
      return
    end

    unless (1..12).cover?(default_month)
      errors.add(:default_month, "must be between 1 and 12")
      return
    end

    max_day = DAYS_IN_MONTH[default_month]
    unless (1..max_day).cover?(default_day)
      errors.add(:default_day, "must be between 1 and #{max_day} for month #{default_month}")
    end
  end
end
