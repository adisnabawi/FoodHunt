class StaticPagesController < ApplicationController
  def index
    @latest = Recipe.with_attached_image.includes(:user).order(created_at: :desc).limit(6)
    @restaurant_count = Recipe.count
  end
end
