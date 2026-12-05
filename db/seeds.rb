# Restaurant data © OpenStreetMap contributors (ODbL 1.0). Users, menus and
# comments are made up. See README for usage.
require "json"
require_relative "seeds/cover_art"

if Rails.env.production? && ENV["SEED_ALLOW_PRODUCTION"] != "1"
  abort "Refusing to seed demo data in production. Set SEED_ALLOW_PRODUCTION=1 if you really mean it."
end

rng = Random.new(2026)
limit = Integer(ENV.fetch("SEED_RESTAURANTS", Rails.env.test? ? 20 : 150))

password = ENV["SEED_USER_PASSWORD"].presence
if password.nil?
  password = SecureRandom.base58(16)
  puts "SEED_USER_PASSWORD is blank, so demo users get this password: #{password}" unless Rails.env.test?
elsif password.length < Devise.password_length.min
  abort "SEED_USER_PASSWORD must be at least #{Devise.password_length.min} characters."
end

USERNAMES = %w[
  aisyah.eats hafiz_makan mei.ling.foodie arjun_curry siti.sedap kenji_ramen nurul_nyum
  daniel.kopi priya_spice farid.grill weiwei_dimsum amir.satay chloe.bakes raj_banana_leaf
  liyana.laksa jason_teh_tarik farah.cendol marcus.mamak yusof.roti hannah_noodles
].freeze

users = USERNAMES.map do |username|
  User.find_or_create_by!(email: "#{username.tr('.', '_')}@example.com") do |user|
    user.username = username
    user.password = password
  end
end
puts "Users: #{User.count}" unless Rails.env.test?

CUISINE_RULES = {
  "mamak" => /mamak|kandar|pelita|syed|insaf|ali maju|kayu|roti|naan|tandoor/i,
  "indian" => /banana leaf|curry|briyani|biryani|thali|chettinad|indian|vege/i,
  "malay" => /warung|nasi|kampung|ayam|ikan|tomyam|tom yam|selera|mee|kedai makan|gerai|restoran/i,
  "chinese" => /dim sum|kopitiam|bak kut teh|wantan|chicken rice|noodle|yong tau|hakka|teochew|dragon|hong kong|kitchen/i,
  "japanese" => /sushi|ramen|japan|izakaya|tei|yakiniku|sukiya|don/i,
  "korean" => /korea|seoul|bbq|kimchi|bibimbap/i,
  "thai" => /thai|bangkok|siam/i,
  "western" => /grill|steak|burger|pizza|pasta|cafe|café|bistro|western|kitchen/i,
  "arab" => /arab|kebab|shawarma|mandi|yemen|turkish/i,
  "seafood" => /seafood|ikan bakar|crab|fish/i
}.freeze

MENUS = {
  "mamak" => [ "Roti canai", "Nasi kandar", "Maggi goreng", "Teh tarik", "Roti telur", "Murtabak", "Mee goreng mamak", "Milo ais", "Thosai" ],
  "indian" => [ "Banana leaf rice", "Chicken briyani", "Mutton curry", "Fish head curry", "Masala dosa", "Mango lassi", "Paneer butter masala" ],
  "malay" => [ "Nasi lemak", "Ayam goreng berempah", "Nasi kerabu", "Mee rebus", "Asam pedas", "Sup tulang", "Teh o ais limau", "Kuih muih" ],
  "chinese" => [ "Char kuey teow", "Hainanese chicken rice", "Wantan mee", "Bak kut teh", "Har gow", "Siu mai", "Claypot chicken rice", "Kopi O" ],
  "japanese" => [ "Tonkotsu ramen", "Salmon sushi set", "Chicken katsu don", "Gyoza", "Takoyaki", "Matcha latte" ],
  "korean" => [ "Kimchi jjigae", "Bibimbap", "Korean fried chicken", "Tteokbokki", "Japchae", "Samgyeopsal set" ],
  "thai" => [ "Tom yam goong", "Pad thai", "Green curry", "Mango sticky rice", "Basil chicken rice", "Thai iced tea" ],
  "western" => [ "Chicken chop", "Spaghetti aglio olio", "Beef burger", "Fish and chips", "Caesar salad", "Iced latte" ],
  "arab" => [ "Nasi mandi lamb", "Chicken shawarma", "Hummus", "Falafel plate", "Arabic tea", "Kunafa" ],
  "seafood" => [ "Ikan bakar", "Butter prawns", "Chilli crab", "Salted egg squid", "Kangkung belacan", "Lala soup" ],
  "vietnamese" => [ "Beef pho", "Banh mi", "Fresh spring rolls", "Bun cha", "Vietnamese coffee" ],
  "dessert" => [ "Cendol", "Ais kacang", "Durian crepe", "Mango bingsu", "Pandan cake" ],
  "pizza" => [ "Margherita", "Pepperoni", "BBQ chicken pizza", "Garlic bread", "Iced lemon tea" ],
  "taiwanese" => [ "Braised pork rice", "Popcorn chicken", "Beef noodle soup", "Brown sugar boba" ],
  "local" => [ "Nasi goreng kampung", "Mee hailam", "Ayam penyet", "Kuey teow soup", "Teh tarik", "Roti bakar" ]
}.freeze

LABELS = {
  "mamak" => "Mamak", "indian" => "Indian", "malay" => "Malay", "chinese" => "Chinese", "japanese" => "Japanese",
  "korean" => "Korean", "thai" => "Thai", "western" => "Western", "arab" => "Middle Eastern", "seafood" => "Seafood",
  "vietnamese" => "Vietnamese", "dessert" => "Desserts", "pizza" => "Pizza", "taiwanese" => "Taiwanese", "local" => "Local favourites"
}.freeze

OPENERS = [
  "A neighbourhood %{label} spot in %{area}.",
  "%{label} cooking with a loyal lunch crowd in %{area}.",
  "Unfussy %{label} food in %{area}, worth the detour.",
  "A go-to for %{label} plates around %{area}.",
  "Casual %{label} restaurant serving %{area} and beyond."
].freeze

COMMENTS = [
  "Came for lunch, stayed for dessert. Portions are generous.",
  "Friendly staff and quick service even at peak hour.",
  "The signature dish lives up to the hype. Will be back!",
  "Parking can be tricky on weekends, come early.",
  "Good value for money. Try the drinks too.",
  "Clean place, comfortable seating, solid food.",
  "A bit spicy for me but my friends loved it.",
  "Family-friendly and the kids enjoyed everything.",
  "Perfect for supper after a late night.",
  "Hidden gem! Can't believe I only found it now."
].freeze

def cuisine_for(place)
  tagged = place["cuisine"].to_s.split(";").map(&:strip)
  tagged.each do |c|
    return "mamak" if c.include?("mamak")
    return "malay" if %w[malaysian malay].include?(c)
    return "chinese" if %w[chinese noodle bak_kut_teh dim_sum].include?(c)
    return "japanese" if %w[japanese sushi ramen].include?(c)
    return "western" if %w[western burger steak_house american italian chicken fried_chicken].include?(c)
    return c if MENUS.key?(c)
  end
  CUISINE_RULES.each { |key, pattern| return key if place["name"].match?(pattern) }
  "local"
end

# Dish photos from Wikimedia Commons (see lib/tasks/seed_photos.rake).
PHOTO_DIR = Rails.root.join("db/seeds/photos")
PHOTO_CREDITS = PHOTO_DIR.join("credits.json").then { |path| path.exist? ? JSON.parse(path.read) : {} }
               .select { |slug, _| PHOTO_DIR.join("#{slug}.jpg").exist? }

PHOTO_CREDIT = / Photo: .* via Wikimedia Commons\.\z/
PHOTO_USES = Hash.new(0)

# The menu dish whose photo has been used least, so covers vary.
def photo_for(dishes)
  slug = dishes.map(&:parameterize).select { |s| PHOTO_CREDITS.key?(s) }.min_by { |s| PHOTO_USES[s] } or return
  PHOTO_USES[slug] += 1
  PHOTO_CREDITS[slug].merge("slug" => slug)
end

def photo_credit(photo)
  "#{photo['dish']} by #{photo['author'].truncate(80)}, #{photo['license']}, via Wikimedia Commons"
end

def attach_photo(recipe, photo)
  recipe.image.attach(
    io: File.open(PHOTO_DIR.join("#{photo['slug']}.jpg")),
    filename: "#{recipe.title.parameterize.presence || 'restaurant'}.jpg",
    content_type: "image/jpeg",
    metadata: { "seed_photo" => photo["slug"], "credit" => photo_credit(photo), "credit_url" => photo["source"] }
  )
  # Older seeds put the credit in the description; it now lives on the photo.
  recipe.description = recipe.description.sub(PHOTO_CREDIT, "")
end

data = JSON.parse(File.read(Rails.root.join("db/seeds/restaurants.json")))
places = data.fetch("restaurants")
places = places.sort_by { |p| [ p["street"].present? || p["cuisine"].present? ? 0 : 1, p["name"].downcase ] }.first(limit)

created = 0
places.each_with_index do |place, index|
  title = place["name"].truncate(120)
  next if Recipe.exists?(title: title)

  key = cuisine_for(place)
  label = LABELS.fetch(key)
  area = place["area"].presence || "the #{Geo.nearest_area(place['lat'], place['lon'])[:name]} area"

  noun = { "local" => "local", "dessert" => "dessert", "seafood" => "seafood", "pizza" => "pizza" }.fetch(key, label)
  description = format(OPENERS[index % OPENERS.size], label: noun, area: area).upcase_first
  description += " Halal." if place["halal"] == "yes"
  description += " Opening hours: #{place['hours']}." if place["hours"].present?

  address = [ place["street"].presence, place["area"].presence, place["postcode"].presence ].compact.join(", ")
  directions = []
  directions << "Head to #{address}." if address.present?
  directions << "GPS: #{place['lat']}, #{place['lon']}. Paste it into the map search below."
  directions << "Look for the #{title} signboard."

  recipe = users[index % users.size].recipes.build(
    title: title,
    description: description,
    latitude: place["lat"],
    longitude: place["lon"],
    state: place["state"],
    district: place["district"],
    created_at: rng.rand(1..120).days.ago - rng.rand(0..23).hours
  )
  menu = MENUS.fetch(key).sample(rng.rand(4..6), random: rng)
  menu.each { |dish| recipe.ingredients.build(name: dish) }
  directions.each { |step| recipe.directions.build(step: step) }
  if (photo = photo_for(menu))
    attach_photo(recipe, photo)
  else
    recipe.image.attach(
      io: StringIO.new(CoverArt.render(title: title, label: label, seed: index)),
      filename: "#{title.parameterize.presence || 'restaurant'}.jpg",
      content_type: "image/jpeg"
    )
  end
  recipe.save!

  users.sample(rng.rand(0..3), random: rng).each do |user|
    recipe.comments.create!(user_name: user.username, body: COMMENTS.sample(random: rng),
                            created_at: recipe.created_at + rng.rand(1..72).hours)
  end
  users.sample(rng.rand(0..8), random: rng).each { |user| recipe.upvote_by(user) }
  created += 1
end

# Restaurants seeded before the dish photos existed still have generated
# cover art: swap in a photo of something on their menu.
# SEED_REFRESH_PHOTOS=1 re-picks photos for every seeded restaurant.
refresh = ENV["SEED_REFRESH_PHOTOS"] == "1"
upgraded = 0
Recipe.where(user: users).includes(:ingredients, image_attachment: :blob).order(:id).find_each do |recipe|
  next if recipe.image.blob&.metadata&.key?("seed_photo") && !refresh
  next unless recipe.image.blob&.filename.to_s == "#{recipe.title.parameterize.presence || 'restaurant'}.jpg"

  photo = photo_for(recipe.ingredients.sort_by(&:id).map(&:name)) or next
  attach_photo(recipe, photo)
  # Early seeds called every place without an OSM area "Seri Kembangan".
  if recipe.located?
    recipe.description = recipe.description.sub("the Seri Kembangan area",
                                                 "the #{Geo.nearest_area(recipe.latitude, recipe.longitude)[:name]} area")
  end
  recipe.save!
  upgraded += 1
end

# Fill in state and district for restaurants seeded before they existed.
regions = data.fetch("restaurants").to_h { |p| [ p["name"].truncate(120), p.values_at("state", "district") ] }
Recipe.where(user: users, district: nil).find_each do |recipe|
  state, district = regions[recipe.title]
  recipe.update_columns(state: state, district: district) if state
end

if Visit.none?
  recipes = Recipe.order(:id).to_a
  users.each_with_index do |user, i|
    rng.rand(3..(8 + (users.size - i) * 2)).times do
      recipe = recipes.sample(random: rng)
      at = rng.rand(0..45).days.ago.change(hour: rng.rand(8..23), min: rng.rand(0..59))
      on_site = recipe.located? && rng.rand < 0.4
      CheckIn.new(user: user, recipe: recipe, at: at,
                  latitude: (recipe.latitude if on_site), longitude: (recipe.longitude if on_site)).call
    end
  end
end

unless Rails.env.test?
  puts "Check-ins: #{Visit.count}"
  puts "Restaurants: #{Recipe.count} (#{created} new, #{upgraded} given dish photos)"
  puts "Sign in as any demo user, e.g. #{users.first.email}"
  puts "Restaurant data © OpenStreetMap contributors (ODbL)."
end
