# frozen_string_literal: true

class SpecialDateQuestion < ApplicationRecord
  QUESTION_TYPES = %w[text textarea radio checkbox scale].freeze
  MAX_TEXT_LENGTH = 1000

  belongs_to :special_date
  has_many :letter_question_answers, dependent: :nullify

  validates :slug, presence: true,
                   uniqueness: { scope: :special_date_id, case_sensitive: false },
                   format: { with: /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/, message: :invalid }
  validates :question, presence: true
  validates :question_type, presence: true, inclusion: { in: QUESTION_TYPES }
  validates :position, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :active, inclusion: { in: [ true, false ] }
  validates_with PromptSchemaValidator

  validate :validate_localized_question

  scope :active, -> { where(active: true) }
  scope :ordered, -> { order(position: :asc, id: :asc) }

  def localized_question(locale = I18n.locale)
    localized_value(question, locale)
  end

  def localized_options(locale = I18n.locale)
    return [] unless options.is_a?(Array)

    options.map do |opt|
      {
        "value" => opt["value"].to_s,
        "label" => localized_value(opt["label"], locale)
      }
    end
  end

  def localized_config(locale = I18n.locale)
    return {} unless config.is_a?(Hash)

    result = {}
    result["placeholder"] = localized_value(config["placeholder"], locale) if config["placeholder"].is_a?(Hash)
    result["maxLength"] = config["max_length"].to_i if config["max_length"].present?
    result["maxSelections"] = config["max_selections"].to_i if config["max_selections"].present?
    result["min"] = config["min"].to_i if config["min"].present?
    result["max"] = config["max"].to_i if config["max"].present?
    result["minLabel"] = localized_value(config["min_label"], locale) if config["min_label"].is_a?(Hash)
    result["maxLabel"] = localized_value(config["max_label"], locale) if config["max_label"].is_a?(Hash)
    result
  end

  def default_scale_value
    return nil unless question_type == "scale"

    min = (config["min"] || 1).to_i
    max = (config["max"] || 5).to_i
    ((min + max) / 2.0).ceil
  end

  # Validates and normalizes a raw submitted value into the structured answer hash.
  # Returns [normalized_hash, error_message]. Returns [nil, nil] when blank/unanswered.
  def normalize_answer(raw_value, locale = I18n.locale)
    case question_type
    when "text", "textarea"
      text = raw_value.to_s.strip
      return [ nil, nil ] if text.blank?

      max_len = (config["max_length"] || MAX_TEXT_LENGTH).to_i
      return [ nil, "is too long (maximum #{max_len} characters)" ] if text.length > max_len

      [ { "text" => text }, nil ]
    when "radio"
      val = raw_value.to_s.strip
      return [ nil, nil ] if val.blank?

      match = localized_options(locale).find { |o| o["value"] == val }
      return [ nil, "is not a valid option" ] if match.nil?

      [ { "value" => match["value"], "label" => match["label"] }, nil ]
    when "checkbox"
      vals = Array(raw_value).map { |v| v.to_s.strip }.reject(&:blank?).uniq
      return [ nil, nil ] if vals.empty?

      allowed = localized_options(locale).index_by { |o| o["value"] }
      invalid = vals.reject { |v| allowed.key?(v) }
      return [ nil, "contains an invalid option" ] if invalid.any?

      max_sel = config["max_selections"]&.to_i
      return [ nil, "exceeds maximum selections (#{max_sel})" ] if max_sel && vals.size > max_sel

      matched = vals.map { |v| allowed[v] }
      [ { "values" => matched.map { |o| o["value"] }, "labels" => matched.map { |o| o["label"] } }, nil ]
    when "scale"
      return [ nil, nil ] if raw_value.nil? || raw_value.to_s.strip.blank?

      num = Integer(raw_value, exception: false)
      min = (config["min"] || 1).to_i
      max = (config["max"] || 5).to_i
      return [ nil, "must be between #{min} and #{max}" ] if num.nil? || num < min || num > max

      payload = { "value" => num, "min" => min, "max" => max }
      payload["minLabel"] = localized_value(config["min_label"], locale) if config["min_label"].is_a?(Hash)
      payload["maxLabel"] = localized_value(config["max_label"], locale) if config["max_label"].is_a?(Hash)
      [ payload, nil ]
    else
      [ nil, "has unsupported question type" ]
    end
  end

  private

  def localized_value(hash, locale)
    return "" unless hash.is_a?(Hash)

    loc = locale.to_s
    hash[loc].presence || hash["en"].presence || hash["es"].presence || hash.values.find(&:present?) || ""
  end

  def validate_localized_question
    unless question.is_a?(Hash) && question["en"].to_s.strip.present? && question["es"].to_s.strip.present?
      errors.add(:question, "must include non-empty 'en' and 'es' translations")
    end
  end
end
