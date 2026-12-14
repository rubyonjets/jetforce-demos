require "bundler/setup"
require "rails"
require "action_controller/railtie"
require "securerandom"

module RailsDemo
  class Application < Rails::Application
    config.load_defaults 8.1
    config.api_only = true
    config.eager_load = false
    config.logger = ActiveSupport::Logger.new($stdout)
    config.secret_key_base = ENV.fetch("SECRET_KEY_BASE") { SecureRandom.hex(64) }
  end
end

Rails.application.initialize!
Rails.application.routes.draw do
  root to: ->(_env) { [200, {"content-type" => "text/plain"}, ["Hello from Rails on Jetforce!"]] }
end

run Rails.application
