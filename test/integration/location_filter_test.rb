require "test_helper"

class LocationFilterTest < ActionDispatch::IntegrationTest
  setup do
    recipes(:nasi_lemak).update_columns(latitude: 3.0350, longitude: 101.6200)
  end

  test "filters by a preset area and shows distance" do
    get recipes_path(near: "puchong", radius: 3)
    assert_response :success
    assert_select "h1", "Near Puchong"
    assert_select ".card", 1
    assert_select ".card__distance", /1\.1 km/
    assert_select ".chip.is-active", "Puchong"
    assert_select ".segmented__item.is-active", "3 km"
  end

  test "shows an empty state when nothing is in range" do
    get recipes_path(near: "putrajaya", radius: 1)
    assert_select ".card", 0
    assert_select ".empty", /bigger radius/
  end

  test "filters near the visitor's position" do
    get recipes_path(near: "me", lat: "3.035", lng: "101.620", radius: 1)
    assert_select "h1", "Near you"
    assert_select ".card", 1
  end

  test "near me without a position falls back to everything with a hint" do
    get recipes_path(near: "me")
    assert_select ".card", 1
    assert_select ".location-filter__status", /Couldn't read your location/
  end

  test "ignores unknown areas and odd radii" do
    get recipes_path(near: "atlantis", radius: 9999)
    assert_response :success
    assert_select "h1", "All restaurants"
    assert_select ".chip.is-active", "Anywhere"
    assert_select ".segmented", 0 # no radius without a location
  end

  test "combines with search" do
    get recipes_path(search: "lemak", near: "puchong", radius: 3)
    assert_select ".card", 1
    get recipes_path(search: "lemak", near: "putrajaya", radius: 3)
    assert_select ".card", 0
  end
end
