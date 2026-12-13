# frozen_string_literal: true

class AddNoteToLetters < ActiveRecord::Migration[8.1]
  def change
    add_column :letters, :note, :text
  end
end
