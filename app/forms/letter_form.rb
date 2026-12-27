class LetterForm
  include ActiveModel::Model
  include ActiveModel::Attributes
  include ActiveModel::Validations::Callbacks

  attribute :title, :string
  attribute :email, :string
  attribute :recipient_email, :string
  attribute :recipient_name, :string
  attribute :sender_name, :string
  attribute :current_user_email, :string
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

  attribute :happiness_level, :integer
  attribute :anxiety_level, :integer
  attribute :motivation_level, :integer

  before_validation :normalize_recipient_fields

  validates :title, presence: true, length: { minimum: 3, maximum: 100 }, content_structure: true
  validates :email, presence: true, length: { maximum: Letter::MAX_EMAIL_LENGTH }, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :recipient_email, length: { maximum: Letter::MAX_EMAIL_LENGTH }, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_nil: true
  validates :recipient_name, length: { maximum: Letter::MAX_RECIPIENT_NAME_LENGTH }, allow_blank: true
  validates :sender_name, length: { maximum: Letter::MAX_SENDER_NAME_LENGTH }, allow_blank: true
  validates :content, presence: true, length: { minimum: 80, maximum: 2000 }, content_structure: { min_words: 10 }
  validates :scheduled_at, presence: true
  validates :timezone, presence: true
  validate :scheduled_at_must_be_in_future
  validate :valid_iana_timezone
  validate :recipient_letter_requires_authentication
  validate :creation_limit_not_exceeded
  validate :recipient_creation_limits_not_exceeded
  validate :validate_stamp_availability
  validate :validate_special_date_and_questions

  validates :happiness_level, numericality: { only_integer: true, in: 1..10 }, allow_nil: true
  validates :anxiety_level, numericality: { only_integer: true, in: 1..10 }, allow_nil: true
  validates :motivation_level, numericality: { only_integer: true, in: 1..10 }, allow_nil: true

  attr_reader :letter

  def initialize(attributes = {})
    attrs = attributes ? attributes.to_h.with_indifferent_access : {}

    legacy_stamp = attrs.delete(:stamp_id)
    camel_stamp = attrs.delete(:stampId)
    attrs[:stamp_slug] ||= legacy_stamp || camel_stamp

    camel_sd = attrs.delete(:specialDateSlug)
    attrs[:special_date_slug] ||= camel_sd

    camel_recipient_email = attrs.delete(:recipientEmail)
    attrs[:recipient_email] ||= camel_recipient_email

    camel_recipient_name = attrs.delete(:recipientName)
    attrs[:recipient_name] ||= camel_recipient_name

    camel_sender_name = attrs.delete(:senderName)
    attrs[:sender_name] ||= camel_sender_name

    @raw_question_answers = normalize_raw_question_answers(
      attrs.delete(:question_answers_attributes) || attrs.delete(:questionAnswers)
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
    normalize_recipient_fields
  end

  def to_other_recipient?
    normalized_recipient = recipient_email.to_s.strip.downcase.presence
    normalized_sender = email.to_s.strip.downcase.presence
    normalized_recipient.present? && normalized_recipient != normalized_sender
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

  def question_answers_attributes=(answers)
    @raw_question_answers = normalize_raw_question_answers(answers)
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
        recipient_email: recipient_email,
        recipient_name: recipient_name,
        sender_name: sender_name,
        content: content,
        scheduled_at: utc_time,
        timezone: timezone.presence || "UTC",
        language: language.presence || I18n.locale.to_s,
        status: "pending",
        stamp: resolved_stamp,
        special_date: resolved_special_date
      )

      unless to_other_recipient?
        if any_emotional_snapshot?
          @letter.build_emotional_snapshot(
            happiness_level: happiness_level || 1,
            anxiety_level: anxiety_level || 1,
            motivation_level: motivation_level || 1
          )
        end

        build_prediction("city", prediction_city)
        build_prediction("salary", prediction_salary)
        build_prediction("relationship", prediction_relationship)
        build_prediction("career", prediction_career)
        build_prediction("achievement", prediction_achievement)
        build_prediction("happiness", prediction_happiness)
      end

      build_question_answers

      @letter.save!

      Analytics::TrackEventService.call("letter_created", { email: email })
      if !to_other_recipient? && any_emotional_snapshot?
        Analytics::TrackEventService.call("emotional_snapshot_completed", { email: email })
      end
      if !to_other_recipient? && any_predictions?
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
      SpecialDate.includes(:questions).find_by(slug: special_date_slug.to_s.strip)
    end
  end

  def normalize_raw_question_answers(raw)
    return [] if raw.blank?

    list = raw.is_a?(Hash) ? raw.values : Array(raw)
    list.filter_map do |entry|
      next unless entry.is_a?(Hash) || entry.respond_to?(:to_h)

      h = entry.to_h.with_indifferent_access
      slug = (h[:question_slug] || h[:questionSlug]).to_s.strip
      next if slug.blank?

      { question_slug: slug, value: h[:value] }
    end
  end

  def validate_special_date_and_questions
    @prepared_question_answers = []

    if special_date_slug.blank?
      if (@raw_question_answers || []).any?
        errors.add(:special_date_slug, "is required when submitting question answers")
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

    questions_by_slug = sd.questions.select(&:active?).index_by(&:slug)
    effective_locale = language.presence || I18n.locale.to_s
    seen = Set.new

    (@raw_question_answers || []).each do |item|
      slug = item[:question_slug]
      next if seen.include?(slug)

      seen.add(slug)
      question = questions_by_slug[slug]
      if question.nil?
        errors.add(:question_answers, "question '#{slug}' is not valid for this special date")
        next
      end

      normalized, err = question.normalize_answer(item[:value], effective_locale)
      if err.present?
        errors.add(:question_answers, "question '#{slug}' #{err}")
      elsif normalized.present?
        @prepared_question_answers << {
          special_date_question: question,
          question_slug: question.slug,
          question_type: question.question_type,
          question_snapshot: question.localized_question(effective_locale),
          answer: normalized.to_json,
          position: question.position
        }
      end
    end
  end

  def build_question_answers
    (@prepared_question_answers || []).each do |attrs|
      @letter.question_answers.build(attrs)
    end
  end

  def build_prediction(category, text)
    return if text.blank?
    @letter.predictions.build(category: category, prediction: text)
  end

  def any_emotional_snapshot?
    [ happiness_level, anxiety_level, motivation_level ].any?(&:present?)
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

  def normalize_recipient_fields
    normalized_sender = email.to_s.strip.downcase.presence
    normalized_recipient = recipient_email.to_s.strip.downcase.presence

    if normalized_recipient.blank? || normalized_recipient == normalized_sender
      self.recipient_email = nil
      self.recipient_name = nil
      self.sender_name = nil
    else
      self.recipient_email = normalized_recipient
      self.recipient_name = recipient_name.to_s.strip.presence
      self.sender_name = sender_name.to_s.strip.presence
      clear_self_only_reflection_fields
    end
  end

  def clear_self_only_reflection_fields
    self.happiness_level = nil
    self.anxiety_level = nil
    self.motivation_level = nil
    self.prediction_city = nil
    self.prediction_salary = nil
    self.prediction_relationship = nil
    self.prediction_career = nil
    self.prediction_achievement = nil
    self.prediction_happiness = nil
  end

  def recipient_letter_requires_authentication
    return unless to_other_recipient?
    return if current_user_email.present?

    errors.add(:base, I18n.t("errors.messages.recipient_letter_requires_auth"))
  end

  def creation_limit_not_exceeded
    return if Rails.env.development?
    return if email.blank?
    normalized_email = email.strip.downcase
    if Letter.for_email(normalized_email).where("created_at >= ?", 24.hours.ago).count >= 5
      errors.add(:base, I18n.t("errors.messages.letter_rate_limit_exceeded"))
    end
  end

  def recipient_creation_limits_not_exceeded
    return if Rails.env.development?
    return unless to_other_recipient?
    return if email.blank?

    normalized_email = email.strip.downcase
    since = 24.hours.ago

    if Letter.authored_by(normalized_email).sent_to_others.where("created_at >= ?", since).count >= 3
      errors.add(:base, I18n.t("errors.messages.recipient_letter_rate_limit_exceeded"))
    end

    if Letter.authored_by(normalized_email).where(recipient_email: recipient_email).where("created_at >= ?", since).count >= 2
      errors.add(:base, I18n.t("errors.messages.recipient_same_person_rate_limit_exceeded"))
    end
  end
end
