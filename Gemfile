source "https://rubygems.org"

gem "rails", "~> 8.1.4"
gem "propshaft"
gem "puma", ">= 5.0"
gem "bootsnap", require: false
gem "tzinfo-data", platforms: %i[ windows jruby ]

# Database: PostgreSQL everywhere (credentials come from .env / host env vars)
gem "pg", "~> 1.5"

# Loads .env into ENV at boot. The file lives in the app root, never in public/.
gem "dotenv", "~> 3.1"

# Images (Active Storage variants need libvips)
gem "image_processing", ">= 2.0.1"
gem "ruby-vips", "~> 2.3"
gem "aws-sdk-s3", require: false

# App gems
gem "devise", "~> 5.0"
gem "simple_form", "~> 5.3"
gem "cocoon"
gem "will_paginate", "~> 4.0"
gem "acts_as_votable"

group :development, :test do
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"
  gem "bundler-audit", require: false
  gem "brakeman", require: false
  gem "rubocop-rails-omakase", require: false
end

group :development do
  gem "web-console"
end
