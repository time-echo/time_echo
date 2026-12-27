# frozen_string_literal: true

json.data do
  json.docket_number "TE-#{@letter.id.to_s.rjust(5, '0')}"
  json.title @letter.title
  json.content (@letter.opened_at.present? ? @letter.content : nil)
  json.sender_name @letter.sender_name
  json.recipient_name @letter.recipient_name
  json.scheduled_at @letter.scheduled_at&.iso8601
  json.delivered_at @letter.delivered_at&.iso8601
  json.opened_at @letter.opened_at&.iso8601
  json.created_at @letter.created_at&.iso8601
  json.language @letter.language
  json.timezone @letter.timezone
  json.is_wax_broken @letter.opened_at.present?

  if @letter.stamp.present?
    json.stamp do
      json.slug @letter.stamp.slug
      json.name @letter.stamp.localized_name(params[:locale] || I18n.locale)
      json.category_slug @letter.stamp.stamp_category.slug
    end
  else
    json.stamp nil
  end

  if @letter.special_date.present?
    json.special_date do
      json.slug @letter.special_date.slug
      json.title @letter.special_date.localized_title(params[:locale] || I18n.locale)
      json.category @letter.special_date.category
      json.icon_svg @letter.special_date.icon_svg
    end
  else
    json.special_date nil
  end

  if @letter.opened_at.present?
    json.question_answers @letter.question_answers.sort_by { |a| [ a.position, a.id.to_i ] } do |qa|
      json.id qa.id.to_s
      json.question_slug qa.question_slug
      json.question qa.question_snapshot
      json.question_type qa.question_type
      json.answer qa.parsed_answer
      json.position qa.position
    end
  else
    json.question_answers []
  end
end
json.meta({})
