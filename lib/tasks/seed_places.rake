# Adds state and district to db/seeds/restaurants.json with OpenStreetMap's
# Nominatim reverse geocoder. Run once and commit; db:seed stays offline.
#
#   bin/rails seed_places:geocode
namespace :seed_places do
  desc "Reverse-geocode seed restaurants into state and district"
  task geocode: :environment do
    $stdout.sync = true
    path = Rails.root.join("db/seeds/restaurants.json")
    data = JSON.parse(path.read)
    todo = data["restaurants"].select { |place| place["state"].blank? || place["district"].blank? }
    puts "#{todo.size} places to geocode (about #{(todo.size * 1.1 / 60).ceil} min)"

    todo.each_with_index do |place, i|
      region = ReverseGeocoder.lookup(place["lat"], place["lon"])
      if region
        place["state"] = region[:state]
        place["district"] = region[:district]
      else
        puts "  no result for #{place['name']}"
      end
      path.write(JSON.pretty_generate(data) + "\n") if (i % 20).zero? || i == todo.size - 1
      puts "  #{i + 1}/#{todo.size}" if ((i + 1) % 50).zero?
      sleep 1.1 # Nominatim allows one request per second
    end
    path.write(JSON.pretty_generate(data) + "\n")
    puts data["restaurants"].group_by { |p| [ p["state"], p["district"] ] }.transform_values(&:size).inspect
  end
end
