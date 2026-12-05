# Fills in a restaurant's state and district from its coordinates.
class ReverseGeocodeJob < ApplicationJob
  queue_as :default
  limits_concurrency to: 1, key: "nominatim" if respond_to?(:limits_concurrency)

  def perform(recipe)
    return unless recipe.located?

    region = ReverseGeocoder.lookup(recipe.latitude, recipe.longitude) || {}
    recipe.update_columns(state: region[:state], district: region[:district])
  end
end
