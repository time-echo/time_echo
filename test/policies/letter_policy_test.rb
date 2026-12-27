# frozen_string_literal: true

require "test_helper"

class LetterPolicyTest < ActiveSupport::TestCase
  setup do
    @owner_email = "owner@example.com"
    @recipient_email = "recipient@example.com"
    @other_email = "other@example.com"

    @self_pending = build_letter(email: @owner_email, status: "pending")
    @self_delivered = build_letter(email: @owner_email, status: "delivered", delivered_at: 1.day.ago)
    @recipient_pending = build_letter(email: @owner_email, recipient_email: @recipient_email, status: "pending")
    @recipient_delivered = build_letter(email: @owner_email, recipient_email: @recipient_email, status: "delivered", delivered_at: 1.day.ago)
    @recipient_archived = build_letter(email: @owner_email, recipient_email: @recipient_email, status: "archived")
  end

  test "self letter grants owner full permissions and self viewer_role" do
    policy = LetterPolicy.new(@owner_email, @self_pending)
    assert policy.sender?
    assert_not policy.recipient?
    assert_equal "self", policy.viewer_role
    assert policy.show?
    assert policy.archive?
    assert policy.restore?
    assert policy.destroy?
    assert policy.delete?
    assert policy.update_note?
    assert policy.update_predictions?
    assert_not policy.open?

    delivered_policy = LetterPolicy.new(@owner_email, @self_delivered)
    assert delivered_policy.open?
  end

  test "denies all actions for stranger or blank email" do
    [ @other_email, nil, "" ].each do |email|
      policy = LetterPolicy.new(email, @self_pending)
      assert_not policy.sender?
      assert_not policy.recipient?
      assert_nil policy.viewer_role
      assert_not policy.show?
      assert_not policy.archive?
      assert_not policy.restore?
      assert_not policy.destroy?
      assert_not policy.delete?
      assert_not policy.open?
      assert_not policy.update_note?
      assert_not policy.update_predictions?
    end
  end

  test "recipient letter sender permissions before and after delivery" do
    pending_policy = LetterPolicy.new(@owner_email, @recipient_pending)
    assert pending_policy.sender?
    assert_not pending_policy.recipient?
    assert_equal "sender", pending_policy.viewer_role
    assert pending_policy.show?
    assert pending_policy.archive?
    assert pending_policy.restore?
    assert pending_policy.destroy?
    assert_not pending_policy.open?
    assert_not pending_policy.update_note?
    assert_not pending_policy.update_predictions?

    archived_policy = LetterPolicy.new(@owner_email, @recipient_archived)
    assert archived_policy.show?
    assert archived_policy.restore?
    assert archived_policy.destroy?

    delivered_policy = LetterPolicy.new(@owner_email, @recipient_delivered)
    assert delivered_policy.show?
    assert_not delivered_policy.archive?
    assert_not delivered_policy.restore?
    assert_not delivered_policy.destroy?
    assert_not delivered_policy.open?
    assert_not delivered_policy.update_note?
    assert_not delivered_policy.update_predictions?
  end

  test "recipient permissions enforce surprise delivery and read-only archival" do
    pending_policy = LetterPolicy.new(@recipient_email, @recipient_pending)
    assert pending_policy.recipient?
    assert_equal "recipient", pending_policy.viewer_role
    assert_not pending_policy.show?
    assert_not pending_policy.archive?
    assert_not pending_policy.restore?
    assert_not pending_policy.destroy?
    assert_not pending_policy.open?
    assert_not pending_policy.update_note?
    assert_not pending_policy.update_predictions?

    archived_policy = LetterPolicy.new(@recipient_email, @recipient_archived)
    assert_not archived_policy.show?
    assert_not archived_policy.archive?

    delivered_policy = LetterPolicy.new(@recipient_email, @recipient_delivered)
    assert delivered_policy.show?
    assert delivered_policy.archive?
    assert delivered_policy.restore?
    assert delivered_policy.open?
    assert_not delivered_policy.destroy?
    assert_not delivered_policy.update_note?
    assert_not delivered_policy.update_predictions?
  end

  private

  def build_letter(email:, status:, recipient_email: nil, delivered_at: nil)
    letter = Letter.new(
      title: "Capsule",
      email: email,
      recipient_email: recipient_email,
      content: "Deep thoughts",
      scheduled_at: 1.year.from_now,
      delivered_at: delivered_at,
      status: status
    )
    letter.save!(validate: false)
    letter
  end
end
