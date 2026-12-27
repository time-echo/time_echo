# frozen_string_literal: true

class SpecialDateEmailTemplate < ApplicationRecord
  belongs_to :special_date

  normalizes :locale, with: ->(loc) { loc.to_s.strip.downcase }

  validates :locale, presence: true,
                     inclusion: { in: ->(_) { I18n.available_locales.map(&:to_s) } },
                     uniqueness: { scope: :special_date_id, case_sensitive: false }
  validates :subject, presence: true
  validates :preheader, presence: true
  validates :heading, presence: true
  validates :body, presence: true
  validates :cta_text, presence: true
  validates :active, inclusion: { in: [ true, false ] }

  scope :active, -> { where(active: true) }
  scope :for_locale, ->(loc) { where(locale: loc.to_s.strip.downcase) }
end
