require "test_helper"

class CheckInsTest < ActionDispatch::IntegrationTest
  setup do
    @recipe = recipes(:nasi_lemak) # owned by alice
    @recipe.update_columns(latitude: 3.0, longitude: 101.65)
    @hunter = users(:bob)
  end

  test "guests must sign in to check in" do
    post check_in_recipe_path(@recipe)
    assert_redirected_to new_user_session_path
  end

  test "first check-in earns check-in, discovery and trailblazer points plus a badge" do
    sign_in @hunter
    assert_difference "Visit.count", 1 do
      post check_in_recipe_path(@recipe)
    end
    assert_redirected_to recipe_path(@recipe, anchor: "check-in")
    visit = Visit.last
    assert_equal 10 + 40 + 25, visit.points
    assert visit.trailblazer
    assert_not visit.verified
    assert_match "+75 points", flash[:notice]
    assert_match "First Bite", flash[:badge]
  end

  test "a nearby location earns the verified bonus; a far one doesn't" do
    sign_in @hunter
    post check_in_recipe_path(@recipe), params: { latitude: "3.0005", longitude: "101.6502" }
    assert Visit.last.verified

    other = users(:alice)
    result = CheckIn.new(user: other, recipe: Recipe.create!(user: @hunter, title: "Far", description: "x", latitude: 3.0, longitude: 101.65,
                                                             image: fixture_file_upload("food.png", "image/png")),
                         latitude: 3.2, longitude: 101.9).call
    assert result.ok?
    assert_not result.visit.verified
  end

  test "only one check-in per place per day" do
    sign_in @hunter
    post check_in_recipe_path(@recipe)
    assert_no_difference "Visit.count" do
      post check_in_recipe_path(@recipe)
    end
    assert_match "already checked in", flash[:alert]
  end

  test "owners cannot check in at their own restaurant" do
    sign_in users(:alice)
    assert_no_difference "Visit.count" do
      post check_in_recipe_path(@recipe)
    end
    assert_match "your own restaurant", flash[:alert]
  end

  test "repeat visits on later days earn the base points only" do
    CheckIn.new(user: @hunter, recipe: @recipe, at: 2.days.ago).call
    result = CheckIn.new(user: @hunter, recipe: @recipe).call
    assert_equal 10, result.points
  end

  test "passport shows level, streak and badges" do
    CheckIn.new(user: @hunter, recipe: @recipe, at: 1.day.ago).call
    sign_in @hunter
    get passport_path
    assert_response :success
    assert_select ".passport-card__name", "bob"
    assert_select ".badge:not(.is-locked)", text: /First Bite/
    assert_select "progress.progress"
    assert_equal 1, Passport.new(@hunter).streak
  end

  test "leaderboard ranks hunters by points" do
    CheckIn.new(user: @hunter, recipe: @recipe).call
    get leaderboard_path
    assert_response :success
    assert_select ".leaderboard__row", 1
    assert_select ".leaderboard__name strong", "bob"

    get leaderboard_path(period: "all")
    assert_response :success
  end

  test "leaderboard levels come from lifetime points, not the period's" do
    CheckIn.new(user: @hunter, recipe: @recipe, at: 2.months.ago).call
    other = Recipe.create!(user: users(:alice), title: "Other", description: "x", image: fixture_file_upload("food.png", "image/png"))
    CheckIn.new(user: @hunter, recipe: other).call
    get leaderboard_path
    assert_select ".leaderboard__name small", /Taster/
  end
end
