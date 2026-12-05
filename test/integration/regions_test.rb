require "test_helper"

class RegionsTest < ActionDispatch::IntegrationTest
  setup do
    @recipe = recipes(:nasi_lemak)
    @recipe.update_columns(latitude: 3.0350, longitude: 101.6200, state: "Selangor", district: "Petaling")
  end

  test "filters by state and district" do
    get recipes_path(state: "selangor")
    assert_select "h1", "In Selangor"
    assert_select ".card", 1
    assert_select ".chip.is-active", "Selangor"

    get recipes_path(state: "selangor", district: "petaling")
    assert_select "h1", "In Petaling"
    assert_select ".card", 1

    get recipes_path(state: "selangor", district: "sepang")
    assert_select "h1", "In Selangor" # unknown district falls back to the state
  end

  test "ignores unknown states" do
    get recipes_path(state: "atlantis")
    assert_select "h1", "All restaurants"
    assert_select ".card", 1
  end

  test "ranks districts and states by likes plus check-ins" do
    @recipe.upvote_by(users(:bob))
    Visit.create!(user: users(:bob), recipe: @recipe, visited_on: Time.zone.today, points: 10)

    get rankings_path
    assert_response :success
    assert_select ".rankings__row", 1
    assert_select ".rankings__name a[href=?]", recipes_path(state: "selangor", district: "petaling"), "Petaling"
    assert_select ".rankings__score", /2/
    assert_select ".rankings__top a", "Nasi Lemak Corner"

    get rankings_path(level: "state")
    assert_select ".rankings__name a", "Selangor"
  end

  test "rankings without located restaurants show an empty state" do
    @recipe.update_columns(state: nil, district: nil)
    get rankings_path
    assert_select ".empty"
  end
end
