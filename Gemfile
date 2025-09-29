source "https://rubygems.org"

# Core Rails framework
gem "rails", "~> 8.0.2"

# Web server
gem "puma", ">= 5.0"

# Asset pipeline
gem "propshaft"

# Basic Rails frontend (minimal JavaScript needed for weather app)
gem "turbo-rails"

# JSON API support
gem "jbuilder"

# HTTP client for external API requests (ESSENTIAL for weather app)
gem "faraday", "~> 2.14"
gem "faraday-retry", "~> 2.2"

# Windows timezone data
gem "tzinfo-data"

# Application performance
gem "bootsnap", require: false

group :development, :test do
  # Debugging
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"
  
  # Testing framework
  gem "rspec-rails", "~> 6.0"
  gem "rails-controller-testing"
  gem "webmock", "~> 3.18"
  gem "vcr", "~> 6.1"
end

group :development do
  # Web console for debugging
  gem "web-console"
end
