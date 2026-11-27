source "https://rubygems.org"

gem "rails", "~> 8.1.4", ">= 8.1.4.1"
gem "propshaft"
gem "mysql2", "~> 0.5"
gem "puma", ">= 7.2.3"
gem "jsbundling-rails"
gem "turbo-rails"
gem "stimulus-rails"
gem "cssbundling-rails"
gem "jbuilder"
gem "tzinfo-data", platforms: %i[ windows jruby ]
gem "bootsnap", require: false

# Authentication & authorization
gem "devise", "~> 5.0"
gem "cancancan", "~> 3.6"

# Pagination, charts
gem "pagy", "~> 9.3"
gem "chartkick", "~> 5.1"
gem "groupdate", "~> 6.5"

# Uploads (local disk in development, S3 via fog-aws in production)
gem "carrierwave", "~> 3.1"
gem "fog-aws", "~> 3.30"

# Location search, structured logs, payments
gem "geocoder", "~> 1.8"
gem "lograge", "~> 0.14"
gem "stripe", "~> 13.0"

# Background jobs + cache
gem "sidekiq", "~> 7.3"
gem "redis", "~> 5.4"
# connection_pool 3.x changed TimedStack#pop, which Sidekiq 7.3 still calls with a timeout argument.
gem "connection_pool", "~> 2.5"

group :development, :test do
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"
  gem "dotenv-rails", "~> 3.1"
  gem "rspec-rails", "~> 8.0"
  gem "factory_bot_rails", "~> 6.4"
  gem "faker", "~> 3.5"
  gem "bundler-audit", require: false
  gem "brakeman", require: false
  gem "rubocop-rails-omakase", require: false
end

group :development do
  gem "web-console"
  gem "bullet", "~> 8.0"

  # Deployment (Capistrano + Puma + Sidekiq on a VPS)
  gem "capistrano", "~> 3.19", require: false
  gem "capistrano-rails", "~> 1.6", require: false
  gem "capistrano-rbenv", "~> 2.2", require: false
  gem "capistrano3-puma", "~> 8.0", require: false
  gem "capistrano-sidekiq", "~> 3.0", require: false
end

group :test do
  gem "shoulda-matchers", "~> 6.4"
  gem "webmock", "~> 3.24"
  gem "simplecov", require: false
end
