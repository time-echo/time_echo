# frozen_string_literal: true

namespace :special_dates do
  desc "Idempotently seed the Special Dates catalog, guided prompts, and email templates"
  task seed: :environment do
    load Rails.root.join("db/seeds/special_dates.rb")
    load Rails.root.join("db/seeds/special_date_email_templates.rb")
  end

  desc "Idempotently seed Special Date email templates"
  task seed_email_templates: :environment do
    load Rails.root.join("db/seeds/special_date_email_templates.rb")
  end
end
