# frozen_string_literal: true

require "test_helper"

class UserTimelineQueryTest < ActiveSupport::TestCase
  test "filters by archived status" do
    query = UserTimelineQuery.new("test@example.com", Letter.all, status: "archived")
    sql = query.call.to_sql

    assert_includes sql, %("status" = 'archived')
    assert_includes sql, %("email" = 'test@example.com')
  end

  test "filters by delivered status" do
    query = UserTimelineQuery.new("test@example.com", Letter.all, status: "delivered")
    sql = query.call.to_sql

    assert_includes sql, %("status" = 'delivered')
    assert_includes sql, %("email" = 'test@example.com')
  end

  test "filters by scheduled status" do
    query = UserTimelineQuery.new("test@example.com", Letter.all, status: "scheduled")
    sql = query.call.to_sql

    assert_includes sql, %("status" = 'pending')
    assert_includes sql, "scheduled_at"
  end

  test "defaults to active letters ordered by scheduled_at" do
    query = UserTimelineQuery.new("test@example.com", Letter.all)
    sql = query.call.to_sql

    assert_includes sql, %("status" != 'archived')
    assert_includes sql, %("email" = 'test@example.com')
    assert_includes sql, %("scheduled_at" ASC)
  end

  test "box filters separate self, sent, received, and all while enforcing surprise delivery" do
    user = "box_user@example.com"

    self_letter = Letter.new(title: "Self", email: user, content: "Self", scheduled_at: 1.year.from_now, status: "pending")
    self_letter.save!(validate: false)

    sent_letter = Letter.new(title: "Sent", email: user, recipient_email: "other@example.com", content: "Sent", scheduled_at: 1.year.from_now, status: "pending")
    sent_letter.save!(validate: false)

    received_pending = Letter.new(title: "Received Pending", email: "friend@example.com", recipient_email: user, content: "Surprise", scheduled_at: 1.year.from_now, status: "pending")
    received_pending.save!(validate: false)

    received_delivered = Letter.new(title: "Received Delivered", email: "friend@example.com", recipient_email: user, content: "Arrived", scheduled_at: 1.day.ago, delivered_at: 1.day.ago, status: "delivered")
    received_delivered.save!(validate: false)

    received_archived = Letter.new(title: "Received Archived", email: "friend@example.com", recipient_email: user, content: "Archived by recipient", scheduled_at: 2.days.ago, delivered_at: 2.days.ago, recipient_archived_at: 1.hour.ago, status: "delivered")
    received_archived.save!(validate: false)

    assert_equal [ self_letter.id ], UserTimelineQuery.call(user, box: "self").pluck(:id)
    assert_equal [ sent_letter.id ], UserTimelineQuery.call(user, box: "sent").pluck(:id)
    assert_equal [ received_delivered.id ], UserTimelineQuery.call(user, box: "received").pluck(:id)
    assert_equal [ received_archived.id ], UserTimelineQuery.call(user, box: "received", status: "archived").pluck(:id)
    assert_empty UserTimelineQuery.call(user, box: "received", status: "pending").pluck(:id)

    all_active_ids = UserTimelineQuery.call(user, box: "all").pluck(:id)
    assert_includes all_active_ids, self_letter.id
    assert_includes all_active_ids, sent_letter.id
    assert_includes all_active_ids, received_delivered.id
    assert_not_includes all_active_ids, received_pending.id
    assert_not_includes all_active_ids, received_archived.id

    all_archived_ids = UserTimelineQuery.call(user, box: "all", status: "archived").pluck(:id)
    assert_includes all_archived_ids, received_archived.id
  end
end
