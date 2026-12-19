# frozen_string_literal: true

require "test_helper"
require_relative "support/e2e/api_client_helpers"

class E2eTestCase < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper
  include ActionMailer::TestHelper
  include E2e::ApiClientHelpers

  setup do
    ActionMailer::Base.deliveries.clear
    Rack::Attack.reset! if defined?(Rack::Attack)
  end

  teardown do
    ActionMailer::Base.deliveries.clear
    Rack::Attack.reset! if defined?(Rack::Attack)
  end
end
