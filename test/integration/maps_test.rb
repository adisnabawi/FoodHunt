require "test_helper"

class MapsTest < ActionDispatch::IntegrationTest
  test "landing page shows an OpenStreetMap map without any API key" do
    get root_path
    assert_select "#map"
    assert_select "script[src='/leaflet/leaflet.js']"
    assert_select "link[href='/leaflet/leaflet.css']"
    assert_no_match(/maps\.googleapis\.com|googlesyndication/, response.body)
  end

  test "restaurant page has the map and place search" do
    get recipe_path(recipes(:nasi_lemak))
    assert_select "#map"
    assert_select "form#map-search input#map-search-input"
    assert_select "script[src='/leaflet/leaflet.js']"
    assert_select "link[href='/leaflet/leaflet.css']"
    assert_no_match(/maps\.googleapis\.com/, response.body)
  end
end
