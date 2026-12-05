class CommentsController < ApplicationController
  # Comments are anonymous, so throttle them to limit spam.
  rate_limit to: 10, within: 1.minute, only: :create

  def create
    @recipe = Recipe.find(params[:recipe_id])
    @comment = @recipe.comments.build(comment_params)

    if @comment.save
      redirect_to @recipe, notice: "Comment was successfully posted."
    else
      redirect_to @recipe, alert: "Comment could not be saved: #{@comment.errors.full_messages.to_sentence}"
    end
  end

  private

  def comment_params
    params.require(:comment).permit(:user_name, :body)
  end
end
