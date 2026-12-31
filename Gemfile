source "https://rubygems.org"

# Bundle edge Rails instead: gem "rails", github: "rails/rails", branch: "main"
gem "rails", "~> 8.1.4.1"
# Asset pipeline for Rails [https://github.com/rails/propshaft/blob/main/UPGRADING.md]
gem "propshaft"
# Use sqlite3 as the database for Active Record
gem "sqlite3", ">= 2.10.2"
# Use the Puma web server [https://github.com/puma/puma]
gem "puma", ">= 8.0.2"
# Bundle and transpile JavaScript [https://github.com/rails/jsbundling-rails]
gem "jsbundling-rails"
# Hotwire's SPA-like page accelerator [https://turbo.hotwired.dev]
gem "turbo-rails"
# Hotwire's modest JavaScript framework [https://stimulus.hotwired.dev]
gem "stimulus-rails"
# Bundle and process CSS [https://github.com/rails/cssbundling-rails]
gem "cssbundling-rails"
# Build JSON APIs with ease [https://github.com/rails/jbuilder]
gem "jbuilder"
# Use Redis adapter to run Action Cable in production
gem "redis", ">= 5.4.1"
# Action Cable depends on websocket-driver. 0.9.0 fixes GHSA-pf93-24xc-xgxc.
gem "websocket-driver", ">= 0.9.0"

# Use Kredis to get higher-level data types in Redis [https://github.com/rails/kredis]
# gem "kredis"

# Use Active Model has_secure_password [https://guides.rubyonrails.org/active_model_basics.html#securepassword]
# gem "bcrypt", "~> 3.1.7"

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem "tzinfo-data", platforms: [ :windows, :jruby ]

# Reduces boot times through caching; required in config/boot.rb
gem "bootsnap", require: false

# Use Active Storage variants [https://guides.rubyonrails.org/active_storage_overview.html#transforming-images]
gem "image_processing", "~> 2.3"
gem "ruby-vips", "~> 2.0"

# Ordering of SQL relations
gem "acts_as_list"

gem "thruster"

# Mainly for OGP, twitter cards, etc.
gem "meta-tags"

# Ruby 4 no longer ships benchmark as a default gem. Used by /statics/benchmark.
gem "benchmark"

group :development, :test do
  # See https://guides.rubyonrails.org/debugging_rails_applications.html#debugging-with-the-debug-gem
  gem "debug", platforms: [ :mri, :windows ], require: "debug/prelude"

  # Static analysis for security vulnerabilities [https://brakemanscanner.org/]
  gem "brakeman", require: false

  # Omakase Ruby styling [https://github.com/rails/rubocop-rails-omakase/]
  gem "rubocop-rails-omakase", require: false
end

group :development do
  # Use console on exceptions pages [https://github.com/rails/web-console]
  gem "web-console"
end

group :test do
  # Use system testing [https://guides.rubyonrails.org/testing.html#system-testing]
  gem "capybara"
  gem "selenium-webdriver"
  gem "minitest-mock"
end

gem "sitepress-rails", "~> 4.1.1"

gem "markdown-rails", "~> 2.2"

gem "rouge", "~> 5.1"

gem "rack-cors"
