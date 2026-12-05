class RecipesController < ApplicationController
  before_action :find_recipe, only: [ :show, :edit, :update, :destroy ]
  before_action :authenticate_user!, except: [ :index, :show ]
  before_action :require_owner!, only: [ :edit, :update, :destroy ]

  def index
    recipes = params[:search].present? ? Recipe.search(params[:search]) : Recipe.all
    @recipe = recipes.with_attached_image
                     .order(created_at: :desc)
                     .paginate(page: params[:page], per_page: 9)
  end

  def show
    @comments = @recipe.comments.order(:created_at)
    @comment = Comment.new
  end

  def upvote
    @recipe = Recipe.find(params[:id])
    @recipe.upvote_by current_user
    redirect_to recipe_path(@recipe)
  end

  def new
    @recipe = current_user.recipes.build
  end

  def create
    @recipe = current_user.recipes.build(recipe_params)
    if @recipe.save
      PostMailer.post_created(current_user).deliver_later
      redirect_to @recipe, notice: "Successfully created new restaurant"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @recipe.update(recipe_params)
      redirect_to @recipe
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @recipe.destroy
    redirect_to root_path, notice: "Successfully deleted restaurant"
  end

  private

  def recipe_params
    params.require(:recipe).permit(:title, :description, :image,
                                   ingredients_attributes: [ :id, :name, :_destroy ],
                                   directions_attributes: [ :id, :step, :_destroy ])
  end

  def require_owner!
    return if @recipe.user_id == current_user.id

    redirect_to recipe_path(@recipe), alert: "You can only change restaurants you created."
  end

  def find_recipe
    @recipe = Recipe.find(params[:id])
  end
end
