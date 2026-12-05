require "test_helper"

class RecipesTest < ActionDispatch::IntegrationTest
  setup do
    @recipe = recipes(:nasi_lemak)
    @owner = users(:alice)
    @other = users(:bob)
  end

  test "landing page renders" do
    get root_path
    assert_response :success
    assert_select "h1.brand-heading", "Food-Hunt"
  end

  test "lists and searches restaurants" do
    get recipes_path
    assert_response :success
    assert_select ".recipe h2", /nasi lemak/i

    get recipes_path(search: "lemak")
    assert_select ".recipe", 1

    get recipes_path(search: "no-such-place")
    assert_select ".recipe", 0
  end

  test "shows a restaurant with its menu and comments" do
    get recipe_path(@recipe)
    assert_response :success
    assert_select "h1", "Nasi Lemak Corner"
    assert_match "Sambal", response.body
    assert_match "Very tasty!", response.body
  end

  test "guests must sign in to create a restaurant" do
    get new_recipe_path
    assert_redirected_to new_user_session_path
  end

  test "signed-in user creates a restaurant with an image" do
    sign_in @owner
    assert_difference -> { Recipe.count } => 1, -> { Ingredient.count } => 1 do
      post recipes_path, params: { recipe: {
        title: "Roti Canai Spot", description: "Crispy roti",
        image: fixture_file_upload("food.png", "image/png"),
        ingredients_attributes: { "0" => { name: "Roti canai" } }
      } }
    end
    recipe = Recipe.order(:id).last
    assert_redirected_to recipe_path(recipe)
    assert recipe.image.attached?
    assert_equal @owner, recipe.user
  end

  test "creating a restaurant without an image fails" do
    sign_in @owner
    assert_no_difference "Recipe.count" do
      post recipes_path, params: { recipe: { title: "No pic", description: "Nothing" } }
    end
    assert_response :unprocessable_entity
  end

  test "owner can edit and delete their restaurant" do
    sign_in @owner
    get edit_recipe_path(@recipe)
    assert_response :success

    patch recipe_path(@recipe), params: { recipe: { title: "Renamed" } }
    assert_redirected_to recipe_path(@recipe)
    assert_equal "Renamed", @recipe.reload.title

    assert_difference "Recipe.count", -1 do
      delete recipe_path(@recipe)
    end
  end

  test "other users cannot edit or delete someone else's restaurant" do
    sign_in @other
    get edit_recipe_path(@recipe)
    assert_redirected_to recipe_path(@recipe)

    patch recipe_path(@recipe), params: { recipe: { title: "Hijacked" } }
    assert_equal "Nasi Lemak Corner", @recipe.reload.title

    assert_no_difference "Recipe.count" do
      delete recipe_path(@recipe)
    end
  end

  test "edit and delete buttons only show for the owner" do
    sign_in @other
    get recipe_path(@recipe)
    assert_select "a", text: "Edit", count: 0

    sign_in @owner
    get recipe_path(@recipe)
    assert_select "a", text: "Edit", count: 1
  end

  test "signed-in user can like a restaurant" do
    sign_in @other
    put like_recipe_path(@recipe)
    assert_redirected_to recipe_path(@recipe)
    assert_equal 1, @recipe.get_upvotes.size
  end

  test "creating a restaurant emails the owner" do
    sign_in @owner
    assert_enqueued_emails 1 do
      post recipes_path, params: { recipe: {
        title: "Satay", description: "Grilled", image: fixture_file_upload("food.png", "image/png")
      } }
    end
  end
end
