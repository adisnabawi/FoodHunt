class PassportsController < ApplicationController
  before_action :authenticate_user!

  def show
    @passport = Passport.new(current_user)
  end
end
