# frozen_string_literal: true

class CreateLetterQuestionAnswers < ActiveRecord::Migration[8.1]
  def change
    create_table :letter_question_answers do |t|
      t.references :letter, null: false, foreign_key: { on_delete: :cascade }
      t.references :special_date_question, null: true, foreign_key: { on_delete: :nullify }
      t.string :question_slug, null: false
      t.string :question_type, null: false
      t.text :question_snapshot, null: false
      t.text :answer, null: false
      t.integer :position, default: 0, null: false

      t.timestamps
    end

    add_index :letter_question_answers, [ :letter_id, :position ]
    add_index :letter_question_answers,
      [ :letter_id, :special_date_question_id ],
      unique: true,
      where: "special_date_question_id IS NOT NULL",
      name: "index_letter_question_answers_unique_per_question"
  end
end
