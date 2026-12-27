class Letter < ApplicationRecord
  include LetterStateMachine

  encrypts :title
  encrypts :content
  encrypts :note
  encrypts :recipient_name
  encrypts :sender_name
  belongs_to :stamp, optional: true
  belongs_to :special_date, optional: true
  has_many :predictions, dependent: :destroy
  has_many :question_answers, class_name: "LetterQuestionAnswer", dependent: :destroy
  has_one :emotional_snapshot, dependent: :destroy

  normalizes :email, with: ->(email) { email.strip.downcase }
  normalizes :recipient_email, with: ->(recipient_email) { recipient_email.to_s.strip.downcase.presence }

  before_validation :clear_self_recipient_email

  alias_attribute :deliver_at, :scheduled_at

  STATUSES = %w[pending queued delivered failed archived].freeze
  MAX_RECIPIENT_NAME_LENGTH = 50
  MAX_SENDER_NAME_LENGTH = 50
  MAX_EMAIL_LENGTH = 254

  attribute :language, :string, default: -> { I18n.locale.to_s }
  attribute :timezone, :string, default: -> { Time.zone&.name || "America/Bogota" }

  validates :title, presence: true, length: { minimum: 3, maximum: 100 }
  validates :email, presence: true, length: { maximum: MAX_EMAIL_LENGTH }, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :recipient_email, length: { maximum: MAX_EMAIL_LENGTH }, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_nil: true
  validates :recipient_name, length: { maximum: MAX_RECIPIENT_NAME_LENGTH }, allow_blank: true
  validates :sender_name, length: { maximum: MAX_SENDER_NAME_LENGTH }, allow_blank: true
  validates :content, presence: true
  validates :scheduled_at, presence: true
  validates :timezone, presence: true
  validates :status, inclusion: { in: STATUSES }
  validates :language, presence: true, inclusion: { in: I18n.available_locales.map(&:to_s) }
  validates :reveal_happiness, :reveal_anxiety, :reveal_motivation, numericality: { only_integer: true, in: 1..10 }, allow_nil: true
  validates :note, length: { maximum: 1500 }, allow_nil: true

  validate :scheduled_at_must_be_in_future, on: :create
  validate :valid_iana_timezone

  scope :pending, -> { where(status: "pending").where("scheduled_at <= ?", Time.current) }
  scope :scheduled, -> { where(status: "pending").where("scheduled_at > ?", Time.current) }
  scope :delivered, -> { where(status: "delivered").order(delivered_at: :desc) }
  scope :active, -> { where.not(status: "archived") }
  scope :archived, -> { where(status: "archived").order(updated_at: :desc) }
  scope :for_email, ->(email) { where(email: email) }
  scope :for_self, -> { where(recipient_email: nil) }
  scope :sent_to_others, -> { where.not(recipient_email: nil) }
  scope :authored_by, ->(email) { where(email: email.to_s.strip.downcase) }
  scope :received_by, ->(email) { where(recipient_email: email.to_s.strip.downcase, status: "delivered") }

  def to_other_recipient?
    recipient_email.present? && recipient_email != email
  end

  def for_self?
    !to_other_recipient?
  end

  def delivery_email
    recipient_email.presence || email
  end

  def recipient_access_token
    signed_id(purpose: :recipient_access)
  end

  def recipient_archived?
    recipient_archived_at.present?
  end

  def pending?
    status == "pending"
  end

  def queued?
    status == "queued"
  end

  def delivered?
    status == "delivered"
  end

  def failed?
    status == "failed"
  end

  def archived?
    status == "archived"
  end

  def local_scheduled_at
    return nil unless scheduled_at
    tz = Time.find_zone(timezone) || Time.find_zone("UTC")
    scheduled_at.in_time_zone(tz)
  end

  def countdown_seconds
    return 0 if delivered? || archived?
    [ (scheduled_at - Time.current).to_i, 0 ].max
  end

  private

  def scheduled_at_must_be_in_future
    return if scheduled_at.blank?

    tz = Time.find_zone(timezone) || Time.find_zone("UTC")
    min_scheduled_at = tz.now.beginning_of_day + 3.days
    if scheduled_at < min_scheduled_at
      errors.add(:scheduled_at, :must_be_in_future)
      errors.add(:deliver_at, :must_be_in_future) if errors[:deliver_at].empty?
    end
  end

  def clear_self_recipient_email
    return if recipient_email.blank? || email.blank?

    self.recipient_email = nil if recipient_email.to_s.strip.downcase == email.to_s.strip.downcase
  end

  def valid_iana_timezone
    return if timezone.blank?
    unless Time.find_zone(timezone)
      errors.add(:timezone, :invalid_timezone)
    end
  end
end
