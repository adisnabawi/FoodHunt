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
