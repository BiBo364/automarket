require_relative "boot"

require "rails"
# Pick the frameworks you want:
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
# require "active_storage/engine"
require "action_controller/railtie"
require "action_mailer/railtie"
# require "action_mailbox/engine"
# require "action_text/engine"
require "action_view/railtie"
require "action_cable/engine"
# require "rails/test_unit/railtie"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module Automarket
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.1

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    config.autoload_lib(ignore: %w[assets tasks])

    # Times are stored in UTC and shown in Vietnam time.
    config.time_zone = "Asia/Ho_Chi_Minh"

    # Background jobs (mailers, geocoding, price-drop alerts) run on Sidekiq + Redis.
    config.active_job.queue_adapter = :sidekiq

    # One JSON line per request instead of Rails' multi-line request logs.
    config.lograge.enabled = true
    config.lograge.formatter = Lograge::Formatters::Json.new
    config.lograge.custom_payload do |controller|
      { user_id: controller.try(:current_user)&.id, ip: controller.request.remote_ip }
    end
    config.lograge.custom_options = lambda do |event|
      params = event.payload[:params].to_h.except("controller", "action", "format", "authenticity_token")
      { time: Time.current.iso8601, params: params.presence }.compact
    end

    config.generators do |g|
      g.system_tests = nil
      g.test_framework :rspec, fixtures: false, view_specs: false, helper_specs: false, routing_specs: false
      g.factory_bot dir: "spec/factories"
    end
  end
end
