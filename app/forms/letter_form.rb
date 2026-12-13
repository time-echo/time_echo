class LetterForm
  include ActiveModel::Model
  include ActiveModel::Attributes

  attribute :title, :string
  attribute :email, :string
  attribute :content, :string
  attribute :scheduled_at
  attribute :timezone, :string, default: -> { Time.zone&.name || "America/Bogota" }
  attribute :language, :string, default: -> { I18n.locale.to_s }
  attribute :stamp_slug, :string
  attribute :special_date_slug, :string

  attribute :prediction_city, :string
  attribute :prediction_salary, :string
  attribute :prediction_relationship, :string
  attribute :prediction_career, :string
  attribute :prediction_achievement, :string
  attribute :prediction_happiness, :string

  attribute :happiness_level, :integer, default: 5
  attribute :anxiety_level, :integer, default: 5
  attribute :motivation_level, :integer, default: 5

  validates :title, presence: true, length: { minimum: 3, maximum: 100 }, content_structure: true
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :content, presence: true, length: { minimum: 80, maximum: 2000 }, content_structure: { min_words: 10 }
  validates :scheduled_at, presence: true
  validates :timezone, presence: true
  validate :scheduled_at_must_be_in_future
  validate :valid_iana_timezone
  validate :creation_limit_not_exceeded
  validate :validate_stamp_availability
  validate :validate_special_date_and_prompts

  validates :happiness_level, presence: true, numericality: { only_integer: true, in: 1..10 }
  validates :anxiety_level, presence: true, numericality: { only_integer: true, in: 1..10 }
  validates :motivation_level, presence: true, numericality: { only_integer: true, in: 1..10 }

  attr_reader :letter

  def initialize(attributes = {})
    attrs = attributes ? attributes.to_h.with_indifferent_access : {}

    legacy_stamp = attrs.delete(:stamp_id)
    camel_stamp = attrs.delete(:stampId)
    attrs[:stamp_slug] ||= legacy_stamp || camel_stamp

    camel_sd = attrs.delete(:specialDateSlug)
    attrs[:special_date_slug] ||= camel_sd

    @raw_prompt_answers = normalize_raw_prompt_answers(
      attrs.delete(:prompt_answers_attributes) || attrs.delete(:promptAnswers)
    )

    snap = attrs.delete(:emotional_snapshot_attributes)
    if snap.present?
      attrs[:happiness_level] ||= snap[:happiness_level]
      attrs[:anxiety_level] ||= snap[:anxiety_level]
      attrs[:motivation_level] ||= snap[:motivation_level]
    end

    preds = attrs.delete(:predictions_attributes)
    if preds.present?
      list = preds.is_a?(Hash) ? preds.values : Array(preds)
      list.each do |p|
        cat = p[:category].to_s
        attrs["prediction_#{cat}"] ||= p[:prediction] if Prediction::CATEGORIES.include?(cat)
      end
    end

    super(attrs)
  end

  def emotional_snapshot_attributes=(snap)
    return if snap.blank?

    self.happiness_level = snap[:happiness_level] if snap[:happiness_level].present?
    self.anxiety_level = snap[:anxiety_level] if snap[:anxiety_level].present?
    self.motivation_level = snap[:motivation_level] if snap[:motivation_level].present?
  end

  def predictions_attributes=(preds)
    return if preds.blank?

    list = preds.is_a?(Hash) ? preds.values : Array(preds)
    list.each do |p|
      cat = p[:category].to_s
      public_send("prediction_#{cat}=", p[:prediction]) if Prediction::CATEGORIES.include?(cat)
    end
  end

  def deliver_at
    scheduled_at
  end

  def deliver_at=(val)
    self.scheduled_at = val
  end

  def stamp_id=(val)
    self.stamp_slug ||= val
  end

  def stampId=(val)
    self.stamp_slug ||= val
  end

  def prompt_answers_attributes=(answers)
    @raw_prompt_answers = normalize_raw_prompt_answers(answers)
  end

  def parsed_utc_scheduled_at
    val = scheduled_at
    return nil if val.blank?
    return val.utc if val.is_a?(Time) || val.is_a?(ActiveSupport::TimeWithZone)

    tz = Time.find_zone(timezone) || Time.find_zone("UTC")
    if val.is_a?(Date)
      tz.local(val.year, val.month, val.day).utc
    elsif val.is_a?(String)
      parsed = begin
        tz.parse(val)
      rescue ArgumentError, TypeError
        nil
      end
      parsed&.utc
    else
      nil
    end
  end

  def save
    return false unless valid?

    utc_time = parsed_utc_scheduled_at

    Letter.transaction do
      @letter = Letter.new(
        title: title,
        email: email,
        content: content,
        scheduled_at: utc_time,
        timezone: timezone.presence || "UTC",
        language: language.presence || I18n.locale.to_s,
        status: "pending",
        stamp: resolved_stamp,
        special_date: resolved_special_date
      )

      @letter.build_emotional_snapshot(
        happiness_level: happiness_level,
        anxiety_level: anxiety_level,
        motivation_level: motivation_level
      )

      build_prediction("city", prediction_city)
      build_prediction("salary", prediction_salary)
      build_prediction("relationship", prediction_relationship)
      build_prediction("career", prediction_career)
      build_prediction("achievement", prediction_achievement)
      build_prediction("happiness", prediction_happiness)

      build_prompt_answers

      @letter.save!

      Analytics::TrackEventService.call("letter_created", { email: email })
      Analytics::TrackEventService.call("emotional_snapshot_completed", { email: email })
      if any_predictions?
        Analytics::TrackEventService.call("predictions_completed", { email: email })
      end

      true
    end
  rescue ActiveRecord::RecordInvalid => e
    errors.add(:base, e.message)
    false
  end

  private

  def validate_stamp_availability
    return if stamp_slug.blank?

    resolved = resolved_stamp
    if resolved.nil?
      errors.add(:stamp_slug, :invalid)
    elsif !resolved.active? || !resolved.stamp_category&.active?
      errors.add(:stamp_slug, :unavailable)
    end
  end

  def resolved_stamp
    return @resolved_stamp if defined?(@resolved_stamp)

    @resolved_stamp = if stamp_slug.present?
      Stamp.find_by(slug: stamp_slug.to_s.strip)
    end
  end

  def resolved_special_date
    return @resolved_special_date if defined?(@resolved_special_date)

    @resolved_special_date = if special_date_slug.present?
      SpecialDate.includes(:prompts).find_by(slug: special_date_slug.to_s.strip)
    end
  end

  def normalize_raw_prompt_answers(raw)
    return [] if raw.blank?

    list = raw.is_a?(Hash) ? raw.values : Array(raw)
    list.filter_map do |entry|
      next unless entry.is_a?(Hash) || entry.respond_to?(:to_h)

      h = entry.to_h.with_indifferent_access
      slug = (h[:prompt_slug] || h[:promptSlug]).to_s.strip
      next if slug.blank?

      { prompt_slug: slug, value: h[:value] }
    end
  end

  def validate_special_date_and_prompts
    @prepared_prompt_answers = []

    if special_date_slug.blank?
      if (@raw_prompt_answers || []).any?
        errors.add(:special_date_slug, "is required when submitting prompt answers")
      end
      return
    end

    sd = resolved_special_date
    if sd.nil?
      errors.add(:special_date_slug, :invalid)
      return
    elsif !sd.active?
      errors.add(:special_date_slug, :unavailable)
      return
    end

    prompts_by_slug = sd.prompts.select(&:active?).index_by(&:slug)
    effective_locale = language.presence || I18n.locale.to_s
    seen = Set.new
    answered_slugs = Set.new

    (@raw_prompt_answers || []).each do |item|
      slug = item[:prompt_slug]
      next if seen.include?(slug)

      seen.add(slug)
      prompt = prompts_by_slug[slug]
      if prompt.nil?
        errors.add(:prompt_answers, "prompt '#{slug}' is not valid for this special date")
        next
      end

      normalized, err = prompt.normalize_answer(item[:value], effective_locale)
      if err.present?
        errors.add(:prompt_answers, "prompt '#{slug}' #{err}")
      elsif normalized.present?
        answered_slugs.add(slug)
        @prepared_prompt_answers << {
          special_date_question: prompt,
          prompt_slug: prompt.slug,
          question_type: prompt.question_type,
          question_snapshot: prompt.localized_question(effective_locale),
          answer: normalized.to_json,
          position: prompt.position
        }
      end
    end

    prompts_by_slug.each_value do |prompt|
      next unless prompt.question_type == "scale"
      next if answered_slugs.include?(prompt.slug)

      normalized, _err = prompt.normalize_answer(prompt.default_scale_value, effective_locale)
      next unless normalized.present?

      @prepared_prompt_answers << {
        special_date_question: prompt,
        prompt_slug: prompt.slug,
        question_type: prompt.question_type,
        question_snapshot: prompt.localized_question(effective_locale),
        answer: normalized.to_json,
        position: prompt.position
      }
    end
  end

  def build_prompt_answers
    (@prepared_prompt_answers || []).each do |attrs|
      @letter.prompt_answers.build(attrs)
    end
  end

  def build_prediction(category, text)
    return if text.blank?
    @letter.predictions.build(category: category, prediction: text)
  end

  def any_predictions?
    [
      prediction_city,
      prediction_salary,
      prediction_relationship,
      prediction_career,
      prediction_achievement,
      prediction_happiness
    ].any?(&:present?)
  end

  def scheduled_at_must_be_in_future
    utc_val = parsed_utc_scheduled_at
    if utc_val.blank?
      errors.add(:scheduled_at, :invalid)
      return
    end

    tz = Time.find_zone(timezone) || Time.find_zone("UTC")
    min_scheduled_at = tz.now.beginning_of_day + 3.days
    if utc_val < min_scheduled_at.utc
      errors.add(:scheduled_at, :must_be_in_future)
      errors.add(:deliver_at, :must_be_in_future)
    end
  end

  def valid_iana_timezone
    return if timezone.blank?
    unless Time.find_zone(timezone)
      errors.add(:timezone, :invalid_timezone)
    end
  end

  def creation_limit_not_exceeded
    return if Rails.env.development?
    return if email.blank?
    normalized_email = email.strip.downcase
    if Letter.for_email(normalized_email).where("created_at >= ?", 24.hours.ago).count >= 5
      errors.add(:base, I18n.t("errors.messages.letter_rate_limit_exceeded"))
    end
  end
end
