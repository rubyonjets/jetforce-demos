require "bundler/setup"
require "rails"
require "action_controller/railtie"
require "active_job/railtie"
require "active_record/railtie"
require "solid_queue"

module RailsPostgres
  class Application < Rails::Application
    config.load_defaults 8.1
    config.api_only = true
    config.eager_load = Rails.env.production?
    config.logger = ActiveSupport::Logger.new($stdout)
    config.log_level = :info
    config.active_job.queue_adapter = :solid_queue
    config.active_record.dump_schema_after_migration = false
  end
end
