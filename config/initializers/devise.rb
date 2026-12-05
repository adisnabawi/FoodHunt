# frozen_string_literal: true

Devise.setup do |config|
  require "devise/orm/active_record"

  config.mailer_sender = "adisazizan@gmail.com"
  config.case_insensitive_keys = [ :email ]
  config.strip_whitespace_keys = [ :email ]
  config.email_regexp = /\A[^@\s]+@[^@\s]+\z/
  config.skip_session_storage = [ :http_auth ]

  # Don't reveal whether an email address has an account.
  config.paranoid = true

  config.stretches = Rails.env.test? ? 1 : 12
  config.password_length = 12..128
  config.reconfirmable = true
  config.expire_all_remember_me_on_sign_out = true
  config.reset_password_within = 6.hours
  config.sign_in_after_change_password = true

  config.lock_strategy = :failed_attempts
  config.unlock_strategy = :time
  config.maximum_attempts = 10
  config.unlock_in = 1.hour
  config.last_attempt_warning = false

  config.sign_out_via = :delete
  config.responder.error_status = :unprocessable_content
  config.responder.redirect_status = :see_other
end
