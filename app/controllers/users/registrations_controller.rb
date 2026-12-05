class Users::RegistrationsController < Devise::RegistrationsController
  rate_limit to: 5, within: 1.hour, only: :create,
             with: -> { redirect_back_or_to root_path, alert: "Too many attempts. Please wait a few minutes and try again." }
end
