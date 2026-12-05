source "https://rubygems.org"

gem "rails", "~> 8.1.4"
gem "propshaft"
gem "puma", ">= 5.0"
gem "bootsnap", require: false
gem "tzinfo-data", platforms: %i[ windows jruby ]

# Images (replaces Paperclip) — Active Storage variants need libvips
gem "image_processing", ">= 2.0.1"
gem "ruby-vips", "~> 2.3"

# App gems
gem "devise", "~> 5.0"
gem "simple_form", "~> 5.3"
gem "haml-rails"
gem "cocoon"
gem "will_paginate", "~> 4.0"
gem "acts_as_votable"

group :development, :test do
  gem "sqlite3", ">= 2.1"
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"
  gem "bundler-audit", require: false
  gem "brakeman", require: false
  gem "rubocop-rails-omakase", require: false
end

group :development do
  gem "web-console"
end

group :production do
  gem "pg"
  gem "aws-sdk-s3", require: false
end
