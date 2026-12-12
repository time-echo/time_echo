# frozen_string_literal: true

class CreateSpecialDatePrompts < ActiveRecord::Migration[8.1]
  def change
    create_table :special_date_prompts do |t|
      t.references :special_date, null: false, foreign_key: { on_delete: :cascade }
      t.string :slug, null: false
      t.jsonb :question, default: {}, null: false
      t.string :question_type, default: "textarea", null: false
      t.jsonb :options, default: [], null: false
      t.jsonb :config, default: {}, null: false
      t.integer :position, default: 0, null: false
      t.boolean :active, default: true, null: false

      t.timestamps
    end

    add_index :special_date_prompts, [ :special_date_id, :slug ], unique: true
    add_index :special_date_prompts, [ :special_date_id, :active, :position ], name: "index_sd_prompts_on_sd_id_active_position"
  end
end
