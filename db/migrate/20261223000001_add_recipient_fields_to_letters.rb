# frozen_string_literal: true

class AddRecipientFieldsToLetters < ActiveRecord::Migration[8.1]
  def change
    add_column :letters, :recipient_email, :string, null: true
    add_column :letters, :recipient_name, :text, null: true
    add_column :letters, :sender_name, :text, null: true
    add_column :letters, :recipient_archived_at, :datetime, null: true

    add_index :letters, :recipient_email
    add_index :letters, [ :recipient_email, :status, :delivered_at ],
              name: "index_letters_on_recipient_email_status_delivered_at"
  end
end
