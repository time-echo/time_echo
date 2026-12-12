# frozen_string_literal: true

class AddSpecialDateIdToLetters < ActiveRecord::Migration[8.1]
  def change
    add_reference :letters, :special_date, null: true, foreign_key: { on_delete: :nullify }
  end
end
