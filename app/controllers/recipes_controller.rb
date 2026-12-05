class RecipesController < ApplicationController
  before_action :authenticate_user!, except: [ :index, :show ]
  before_action :find_recipe, only: [ :show, :edit, :update, :destroy, :upvote ]
  before_action :require_owner!, only: [ :edit, :update, :destroy ]

  rate_limit to: 30, within: 1.minute, only: :upvote
  rate_limit to: 10, within: 10.minutes, only: :create

  def index
    recipes = params[:search].present? ? Recipe.search(params[:search]) : Recipe.all
    @location = Geo::Filter.from_params(params)
    @radius_km = @location&.radius_km || params[:radius].to_i.presence_in(Geo::RADII_KM) || Geo::DEFAULT_RADIUS_KM
    recipes = recipes.within(@location.lat, @location.lng, @location.radius_km) if @location
    @regions = Region.tree
    @state, @district = Region.resolve(params[:state], params[:district])
    recipes = recipes.in_region(@state, @district) if @state
    @recipes = recipes.with_attached_image
                      .includes(:user)
                      .order(created_at: :desc)
                      .paginate(page: params[:page], per_page: 12)
  end

  def show
    @comments = @recipe.comments.order(created_at: :desc)
    @comment = Comment.new(user_name: current_user&.username)
    @likes = @recipe.get_upvotes.size
    @liked = user_signed_in? && current_user.voted_up_on?(@recipe)
    @hunters_count = @recipe.visits.distinct.count(:user_id)
    @checked_in_today = user_signed_in? && current_user.visits.exists?(recipe: @recipe, visited_on: Time.zone.today)
  end

  def upvote
    if current_user.voted_up_on?(@recipe)
      @recipe.unliked_by current_user
    else
      @recipe.upvote_by current_user
    end
    redirect_to recipe_path(@recipe, anchor: "like"), status: :see_other
  end

  def new
    @recipe = current_user.recipes.build
  end

  def create
    @recipe = current_user.recipes.build(recipe_params)
    if @recipe.save
      PostMailer.post_created(current_user).deliver_later
      redirect_to @recipe, notice: "Your restaurant is live."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @recipe.update(recipe_params)
      redirect_to @recipe, notice: "Changes saved."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @recipe.destroy
    redirect_to recipes_path, notice: "Restaurant deleted.", status: :see_other
  end

  private

  def recipe_params
    params.require(:recipe).permit(:title, :description, :image, :latitude, :longitude,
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
