class LeaderboardsController < ApplicationController
  def show
    @period = params[:period] == "all" ? "all" : "month"
    scope = @period == "all" ? Visit.all : Visit.this_month

    @points = scope.group(:user_id).order(Arel.sql("SUM(points) DESC")).limit(25).sum(:points)
    @places = scope.where(user_id: @points.keys).group(:user_id).distinct.count(:recipe_id)
    @users = User.where(id: @points.keys).with_attached_avatar.index_by(&:id)
    @lifetime_points = Visit.where(user_id: @points.keys).group(:user_id).sum(:points)
    @my_rank = user_signed_in? ? @points.keys.index(current_user.id)&.succ : nil
  end
end
