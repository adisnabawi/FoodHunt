class Users::SessionsController < Devise::SessionsController
  rate_limit to: 10, within: 3.minutes, only: :create,
             with: -> { redirect_back_or_to root_path, alert: "Too many attempts. Please wait a few minutes and try again." }
end
