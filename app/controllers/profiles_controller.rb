class ProfilesController < ApplicationController
  before_action :authenticate_user!, only: %i[edit update]

  def show
    @user = User.where("LOWER(username) = ?", params[:username].to_s.downcase).first!
    @passport = Passport.new(@user)
    @recipes = @user.recipes.with_attached_image.includes(:user).order(created_at: :desc)
  end

  def edit
    @user = current_user
  end

  # Profile details don't need the current password; email and password
  # changes stay on the Devise account page, which does. A separate copy of
  # the user keeps an invalid username out of the nav when the form re-renders.
  def update
    @user = User.find(current_user.id)

    if @user.update(profile_params)
      @user.avatar.purge_later if remove_avatar? && profile_params[:avatar].blank?
      redirect_to hunter_path(@user.username), notice: "Profile updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def profile_params
    @profile_params ||= params.expect(user: %i[username name bio location favourite_food avatar])
  end

  def remove_avatar?
    params.dig(:user, :remove_avatar) == "1"
  end
end
