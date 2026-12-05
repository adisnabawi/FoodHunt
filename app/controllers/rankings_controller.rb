class RankingsController < ApplicationController
  def show
    @level = params[:level] == "state" ? "state" : "district"
    @stats = @level == "state" ? Region.rank_states : Region.rank_districts
    @top_score = @stats.map(&:score).max.to_i
  end
end
