require_relative "application"

# Buildpacks lists Rake tasks before ECS supplies the runtime variables.
ENV.fetch("DATABASE_URL") if Rails.env.production?
Rails.application.initialize!
