# frozen_string_literal: true

namespace :special_dates do
  desc "Idempotently seed the Special Dates catalog and guided prompts"
  task seed: :environment do
    load Rails.root.join("db/seeds/special_dates.rb")
  end
end
