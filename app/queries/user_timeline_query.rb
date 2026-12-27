# frozen_string_literal: true

class UserTimelineQuery
  BOXES = %w[all self sent received].freeze

  def self.call(email, relation = Letter.all, status: nil, box: nil)
    new(email, relation, status: status, box: box).call
  end

  def initialize(email, relation = Letter.all, status: nil, box: nil)
    @email = email.to_s.strip.downcase
    @relation = relation
    @status = status.to_s.downcase.presence
    normalized_box = box.to_s.downcase.presence
    @box = BOXES.include?(normalized_box) ? normalized_box : "all"
  end

  def call
    case @box
    when "self"
      filter_authored(@relation.authored_by(@email).for_self)
    when "sent"
      filter_authored(@relation.authored_by(@email).sent_to_others)
    when "received"
      filter_received(@relation.received_by(@email))
    else
      filter_all
    end
  end

  private

  def filter_authored(base)
    case @status
    when "archived"
      base.archived
    when "delivered"
      base.delivered
    when "scheduled"
      base.scheduled.order(scheduled_at: :asc)
    when "pending"
      base.where(status: "pending").order(scheduled_at: :asc)
    when "draft"
      base.where(status: "draft").order(updated_at: :desc)
    else
      base.active.order(scheduled_at: :asc)
    end
  end

  def filter_received(base)
    case @status
    when "archived"
      base.where.not(recipient_archived_at: nil).order(recipient_archived_at: :desc)
    when "delivered"
      base.where(recipient_archived_at: nil).order(delivered_at: :desc)
    when "scheduled", "pending", "draft"
      base.none
    else
      base.where(recipient_archived_at: nil).order(delivered_at: :desc)
    end
  end

  def filter_all
    authored = @relation.authored_by(@email)
    received = @relation.received_by(@email)

    case @status
    when "archived"
      authored.where(status: "archived")
              .or(received.where.not(recipient_archived_at: nil))
              .order(updated_at: :desc)
    when "delivered"
      authored.where(status: "delivered")
              .or(received.where(recipient_archived_at: nil))
              .order(delivered_at: :desc)
    when "scheduled"
      authored.scheduled.order(scheduled_at: :asc)
    when "pending"
      authored.where(status: "pending").order(scheduled_at: :asc)
    when "draft"
      authored.where(status: "draft").order(updated_at: :desc)
    else
      authored.active
              .or(received.where(recipient_archived_at: nil))
              .order(scheduled_at: :asc)
    end
  end
end
