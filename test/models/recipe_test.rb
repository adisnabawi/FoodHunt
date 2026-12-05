require "test_helper"

class RecipeTest < ActiveSupport::TestCase
  test "requires title, description and image" do
    recipe = Recipe.new(user: users(:alice))
    assert_not recipe.valid?
    assert_includes recipe.errors.attribute_names, :title
    assert_includes recipe.errors.attribute_names, :description
    assert_includes recipe.errors.attribute_names, :image
  end

  test "search treats SQL wildcards literally" do
    assert_equal [ recipes(:nasi_lemak) ], Recipe.search("lemak").to_a
    assert_empty Recipe.search("%").to_a
  end
end

class RecipeWithinTest < ActiveSupport::TestCase
  setup do
    # ~1.1 km north of the Puchong area centre.
    recipes(:nasi_lemak).update_columns(latitude: 3.0350, longitude: 101.6200)
  end

  test "finds restaurants inside the radius with their distance" do
    found = Recipe.within(3.0250, 101.6200, 3).to_a
    assert_equal [ recipes(:nasi_lemak) ], found
    assert_in_delta 1.11, found.first.distance_km, 0.02
  end

  test "leaves out restaurants beyond the radius or without a location" do
    assert_empty Recipe.within(3.0250, 101.6200, 1).to_a
    recipes(:nasi_lemak).update_columns(latitude: nil, longitude: nil)
    assert_empty Recipe.within(3.0250, 101.6200, 20).to_a
  end

  test "has no distance outside a location query" do
    assert_nil Recipe.first.distance_km
  end
end

class RecipeRegionTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper

  test "moving a restaurant clears its region and looks it up again" do
    recipe = recipes(:nasi_lemak)
    recipe.update_columns(state: "Selangor", district: "Petaling")
    assert_enqueued_with(job: ReverseGeocodeJob) do
      recipe.update!(latitude: 3.1, longitude: 101.7)
    end
    assert_nil recipe.reload.state
  end

  test "reads state and district from a Nominatim address" do
    assert_equal({ state: "Selangor", district: "Hulu Langat" },
                 ReverseGeocoder.parse("ISO3166-2-lvl4" => "MY-10", "district" => "Hulu Langat"))
    assert_equal({ state: "Kuala Lumpur", district: "Kuala Lumpur" },
                 ReverseGeocoder.parse("ISO3166-2-lvl4" => "MY-14", "city" => "Kuala Lumpur"))
    assert_nil ReverseGeocoder.parse({})
  end
end
