# frozen_string_literal: true

class LetterQuestionAnswer < ApplicationRecord
  encrypts :question_snapshot
  encrypts :answer

  belongs_to :letter
  belongs_to :special_date_question, optional: true

  validates :question_slug, presence: true
  validates :question_type, presence: true, inclusion: { in: SpecialDateQuestion::QUESTION_TYPES }
  validates :question_snapshot, presence: true
  validates :answer, presence: true
  validates :position, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  scope :ordered, -> { order(position: :asc, id: :asc) }

  def parsed_answer
    return {} if answer.blank?

    JSON.parse(answer)
  rescue JSON::ParserError
    { "text" => answer.to_s }
  end
end
