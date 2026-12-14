# frozen_string_literal: true

class QuestionSchemaValidator < ActiveModel::Validator
  CHOICE_TYPES = %w[radio checkbox].freeze

  def validate(record)
    validate_options(record)
    validate_config(record)
  end

  private

  def validate_options(record)
    opts = record.options
    unless opts.is_a?(Array)
      record.errors.add(:options, "must be an array")
      return
    end

    if CHOICE_TYPES.include?(record.question_type)
      if opts.size < 2
        record.errors.add(:options, "must contain at least 2 options for #{record.question_type}")
        return
      end

      opts.each_with_index do |opt, idx|
        unless opt.is_a?(Hash) && opt["value"].to_s.strip.present? && opt["label"].is_a?(Hash) && opt["label"]["en"].to_s.strip.present?
          record.errors.add(:options, "option at index #{idx} must have a value and localized label")
        end
      end
    end
  end

  def validate_config(record)
    cfg = record.config
    unless cfg.is_a?(Hash)
      record.errors.add(:config, "must be a JSON object")
      return
    end

    if record.question_type == "scale"
      min = cfg["min"]
      max = cfg["max"]
      if min.present? && max.present? && min.to_i >= max.to_i
        record.errors.add(:config, "scale min must be less than max")
      end
    end
  end
end
