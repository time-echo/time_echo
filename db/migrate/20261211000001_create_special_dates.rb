# frozen_string_literal: true

class CreateSpecialDates < ActiveRecord::Migration[8.1]
  def change
    create_table :special_dates do |t|
      t.string :slug, null: false
      t.jsonb :title, default: {}, null: false
      t.jsonb :description, default: {}, null: false
      t.jsonb :letter_placeholder, default: {}, null: false
      t.string :category, null: false
      t.text :icon_svg, null: false
      t.integer :default_month
      t.integer :default_day
      t.string :country_code, limit: 2
      t.integer :position, default: 0, null: false
      t.boolean :active, default: true, null: false

      t.timestamps
    end

    add_index :special_dates, :slug, unique: true
    add_index :special_dates, [ :active, :position ]
    add_index :special_dates, :country_code
    add_index :special_dates, :category
    add_index :special_dates, [ :default_month, :default_day ]

    add_check_constraint :special_dates,
      "(default_month IS NULL AND default_day IS NULL) OR (default_month BETWEEN 1 AND 12 AND default_day BETWEEN 1 AND 31)",
      name: "special_dates_valid_default_month_day"
  end
end
