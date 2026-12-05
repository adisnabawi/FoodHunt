class VisitsController < ApplicationController
  before_action :authenticate_user!
  rate_limit to: 20, within: 10.minutes, only: :create

  def create
    recipe = Recipe.find(params[:id])
    result = CheckIn.new(user: current_user, recipe: recipe, latitude: params[:latitude], longitude: params[:longitude]).call

    if result.ok?
      flash[:notice] = "+#{result.points} points · #{result.reasons.map(&:first).join(' · ')}"
      if result.new_badges.any?
        flash[:badge] = "Badge unlocked: #{result.new_badges.map { |b| "#{b.emoji} #{b.name}" }.to_sentence}"
      end
    else
      flash[:alert] = result.error
    end
    redirect_to recipe_path(recipe, anchor: "check-in"), status: :see_other
  end
end
