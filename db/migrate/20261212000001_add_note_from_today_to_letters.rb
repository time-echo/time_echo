# frozen_string_literal: true

class AddNoteFromTodayToLetters < ActiveRecord::Migration[8.1]
  def change
    add_column :letters, :note_from_today, :text
    add_column :letters, :note_from_today_updated_at, :datetime
  end
end
