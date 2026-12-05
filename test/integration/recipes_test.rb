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
    assert_select "h1.hero__title", /favourite/
    assert_select ".card .card__title", /nasi lemak/i
  end

  test "lists and searches restaurants" do
    get recipes_path
    assert_response :success
    assert_select ".card .card__title", /nasi lemak/i

    get recipes_path(search: "LEMAK")
    assert_select ".card", 1

    get recipes_path(search: "no-such-place")
    assert_select ".card", 0
    assert_select ".empty"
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
    assert_select "a[href=?]", edit_recipe_path(@recipe), count: 0
    assert_select "form[action=?] input[name=_method][value=delete]", recipe_path(@recipe), count: 0

    sign_in @owner
    get recipe_path(@recipe)
    assert_select "a[href=?]", edit_recipe_path(@recipe), count: 1
    assert_select "form[action=?] input[name=_method][value=delete]", recipe_path(@recipe), count: 1
  end

  test "signed-in user can like a restaurant" do
    sign_in @other
    put like_recipe_path(@recipe)
    assert_redirected_to recipe_path(@recipe, anchor: "like")
    assert_equal 1, @recipe.get_upvotes.size

    put like_recipe_path(@recipe)
    assert_equal 0, @recipe.reload.get_upvotes.size, "a second click removes the like"
  end

  test "guests cannot like" do
    put like_recipe_path(@recipe)
    assert_redirected_to new_user_session_path
    assert_equal 0, @recipe.get_upvotes.size
  end

  test "an SVG upload is rejected" do
    sign_in @owner
    svg = Rack::Test::UploadedFile.new(StringIO.new(%(<svg xmlns="http://www.w3.org/2000/svg"><script>alert(1)</script></svg>)),
                                       "image/svg+xml", original_filename: "evil.svg")
    assert_no_difference "Recipe.count" do
      post recipes_path, params: { recipe: { title: "Evil", description: "x", image: svg } }
    end
    assert_response :unprocessable_entity
    assert_match "must be a JPEG, PNG, WebP or GIF", response.body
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
