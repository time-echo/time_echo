# frozen_string_literal: true

class SvgMarkupValidator < ActiveModel::EachValidator
  MAX_BYTES = 16_384
  FORBIDDEN_PATTERN = /<\s*(?:script|iframe|object|embed|foreignObject)\b|javascript\s*:|\bon[a-z]+\s*=/i

  def validate_each(record, attribute, value)
    if value.blank?
      record.errors.add(attribute, :blank)
      return
    end

    str = value.to_s.strip
    if str.bytesize > MAX_BYTES
      record.errors.add(attribute, "is too large (maximum #{MAX_BYTES} bytes)")
      return
    end

    unless str.start_with?("<svg") && str.end_with?("</svg>")
      record.errors.add(attribute, "must be a valid <svg>...</svg> element")
      return
    end

    if str.match?(FORBIDDEN_PATTERN)
      record.errors.add(attribute, "contains disallowed SVG content")
    end
  end
end
