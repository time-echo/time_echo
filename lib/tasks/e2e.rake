# frozen_string_literal: true

require "rake/testtask"

namespace :test do
  Rake::TestTask.new(:e2e) do |t|
    t.description = "Run end-to-end API journey tests in test/e2e"
    t.libs << "test"
    t.pattern = "test/e2e/**/*_test.rb"
    t.warning = false
  end
end
