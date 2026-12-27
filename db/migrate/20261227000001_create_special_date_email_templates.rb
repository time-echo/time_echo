# frozen_string_literal: true

class CreateSpecialDateEmailTemplates < ActiveRecord::Migration[8.0]
  def change
    create_table :special_date_email_templates do |t|
      t.references :special_date, null: false, foreign_key: { on_delete: :cascade }
      t.string :locale, null: false, limit: 10
      t.string :subject, null: false
      t.string :preheader, null: false
      t.string :heading, null: false
      t.text :body, null: false
      t.string :cta_text, null: false
      t.boolean :active, null: false, default: true

      t.timestamps
    end

    add_index :special_date_email_templates,
              [ :special_date_id, :locale ],
              unique: true,
              name: "index_sd_email_templates_on_sd_id_and_locale"
  end
end
