# frozen_string_literal: true

policy = LetterPolicy.new(controller.current_user_email, letter)
viewer_role = policy.viewer_role || (letter.for_self? ? "self" : "sender")

json.id letter.id.to_s
json.docket_number "TE-#{letter.id.to_s.rjust(5, '0')}"
json.title letter.title
json.content (letter.pending? && viewer_role == "recipient" ? nil : letter.content)
json.email letter.email
json.recipient_email letter.recipient_email
json.recipient_name letter.recipient_name
json.sender_name letter.sender_name
json.is_recipient_letter letter.to_other_recipient?
json.recipient_archived_at letter.recipient_archived_at&.iso8601
json.viewer_role viewer_role
json.scheduled_at letter.scheduled_at&.iso8601
json.delivered_at letter.delivered_at&.iso8601
json.opened_at letter.opened_at&.iso8601
json.queued_at letter.queued_at&.iso8601
json.status letter.status
json.language letter.language
json.timezone letter.timezone
json.reveal_happiness letter.reveal_happiness
json.reveal_anxiety letter.reveal_anxiety
json.reveal_motivation letter.reveal_motivation
json.is_wax_broken (letter.opened_at.present? && (letter.emotional_snapshot.blank? || letter.reveal_happiness.present?))
json.note letter.note
json.created_at letter.created_at&.iso8601
json.updated_at letter.updated_at&.iso8601

if letter.stamp.present?
  json.stamp do
    json.slug letter.stamp.slug
    json.name letter.stamp.localized_name(params[:locale] || I18n.locale)
    json.category_slug letter.stamp.stamp_category.slug
    json.categorySlug letter.stamp.stamp_category.slug
  end
else
  json.stamp nil
end

if letter.emotional_snapshot.present?
  json.emotional_snapshot do
    json.id letter.emotional_snapshot.id.to_s
    json.letter_id letter.id.to_s
    json.happiness_level letter.emotional_snapshot.happiness_level
    json.anxiety_level letter.emotional_snapshot.anxiety_level
    json.motivation_level letter.emotional_snapshot.motivation_level
    json.created_at letter.emotional_snapshot.created_at&.iso8601
    json.updated_at letter.emotional_snapshot.updated_at&.iso8601
  end
else
  json.emotional_snapshot nil
end

json.predictions letter.predictions do |pred|
  json.id pred.id.to_s
  json.letter_id letter.id.to_s
  json.category pred.category
  json.prediction pred.prediction
  json.reality pred.reality
  json.matched pred.matched
  outcome = pred.matched.nil? ? "pending" : (pred.matched ? "fulfilled" : "diverged")
  json.outcome outcome
  json.created_at pred.created_at&.iso8601
  json.updated_at pred.updated_at&.iso8601
end

if letter.special_date.present?
  json.special_date do
    json.slug letter.special_date.slug
    json.title letter.special_date.localized_title(params[:locale] || I18n.locale)
    json.category letter.special_date.category
    json.icon_svg letter.special_date.icon_svg
  end
else
  json.special_date nil
end

json.question_answers letter.question_answers.sort_by { |a| [ a.position, a.id.to_i ] } do |qa|
  json.id qa.id.to_s
  json.question_slug qa.question_slug
  json.question qa.question_snapshot
  json.question_type qa.question_type
  json.answer qa.parsed_answer
  json.position qa.position
end
