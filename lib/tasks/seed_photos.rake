# Downloads freely licensed dish photos from Wikimedia Commons for the demo
# seeds. Run once and commit the results; db:seed itself never hits the network.
#
#   bin/rails seed_photos:fetch
#
# Writes db/seeds/photos/<dish>.jpg (1200x900) and db/seeds/photos/credits.json.
namespace :seed_photos do
  # Dish name (as used in db/seeds.rb MENUS) => Commons file name.
  # Picked by hand from each dish's Wikipedia article; dishes without a good
  # free photo are left out and fall back to generated cover art.
  PHOTOS = {
    "Roti canai" => "YosriRotiCanai.jpg",
    "Nasi kandar" => "A_plate_of_Nasi_Kandar.jpg",
    "Teh tarik" => "Teh_Tarik_at_the_Iskandar_Curry_House_at_One_Riverside_(DSCF0286).jpg",
    "Murtabak" => "Murtabak.jpg",
    "Milo ais" => "Australian_milo.jpg",
    "Thosai" => "Dosa_at_Sri_Ganesha_Restauran,_Bangkok_(44570742744).jpg",
    "Chicken briyani" => "\"Hyderabadi_Dum_Biryani\".jpg",
    "Mutton curry" => "Bengali_Mutton_Curry.JPG",
    "Fish head curry" => "Fisheadcurry.JPG",
    "Masala dosa" => "Masala_Dosa_2023.jpg",
    "Mango lassi" => "Salt_lassi.jpg",
    "Paneer butter masala" => "Paneer_Makhani_Veggie.jpeg",
    "Nasi lemak" => "Nasi_Lemak_dengan_Chili_Nasi_Lemak_dan_Sotong_Pedas,_di_Penang_Summer_Restaurant.jpg",
    "Ayam goreng berempah" => "Ayam_goreng_in_Jakarta.JPG",
    "Nasi kerabu" => "Nasi_kerabu.jpg",
    "Mee rebus" => "Mee_Rebus_by_Banej,_Singapore_October_2017.jpg",
    "Asam pedas" => "ASAM_PEDAS_IKAN_PARI.jpg",
    "Char kuey teow" => "Char_kway_teow.jpg",
    "Hainanese chicken rice" => "Hainanese_Chicken_Rice.jpg",
    "Bak kut teh" => "Song_Fa_Bak_Kut_Teh,_New_Bridge_Rd,_Singapore_(2023)_06.jpg",
    "Har gow" => "Steamed_prawn_dumplings.jpg",
    "Siu mai" => "Yellow_dim_sum_in_steamer_basket.jpg",
    "Claypot chicken rice" => "Claypot_Chicken_Rice,_Singapore.JPG",
    "Tonkotsu ramen" => "Tonkotsu_ramen.JPG",
    "Salmon sushi set" => "Sushi_platter.jpg",
    "Chicken katsu don" => "Katsudon_001.jpg",
    "Gyoza" => "台灣南投草屯水餃Nantou,_Taiwan_Caotun_dumplings.jpg",
    "Takoyaki" => "ソースとポン酢のたこ焼き.jpg",
    "Kimchi jjigae" => "Korean_stew_dish_-_Kimchi-jjigae_Kimchi_Stew_2019_(01).jpg",
    "Bibimbap" => "Dolsot-bibimbap.jpg",
    "Korean fried chicken" => "Iksan_City_48_Korean_Style_Fried_chicken.jpg",
    "Tteokbokki" => "Tteokbokki.JPG",
    "Samgyeopsal set" => "Samgyeopsal-gui.jpg",
    "Tom yam goong" => "Tom_yam_kung_maenam.jpg",
    "Pad thai" => "Phat_Thai_kung_Chang_Khien_street_stall.jpg",
    "Green curry" => "Thai_green_chicken_curry_and_roti.jpg",
    "Mango sticky rice" => "Mango_sticy_rice_(3859549574).jpg",
    "Basil chicken rice" => "Basil_fried_crispy_pork_with_rice_-_Chiang_Mai_-_2017-07-11_(002).jpg",
    "Thai iced tea" => "Cha_yen.JPG",
    "Chicken chop" => "Chicken_Chops_and_Chips_Red_Tea_House.jpg",
    "Spaghetti aglio olio" => "Aglio_e_olio.jpg",
    "Beef burger" => "RedDot_Burger.jpg",
    "Fish and chips" => "Fish_and_chips_blackpool.jpg",
    "Caesar salad" => "Caesar_salad_(2).jpg",
    "Iced latte" => "Caffe_Latte_at_Pulse_Cafe.jpg",
    "Chicken shawarma" => "Shawarma_2.jpg",
    "Hummus" => "Lebanese_style_hummus.jpg",
    "Falafel plate" => "Falafels_2.jpg",
    "Arabic tea" => "Arabic_tea.jpg",
    "Kunafa" => "Künefe.jpg",
    "Ikan bakar" => "Gurame_bakar_kecap_2.JPG",
    "Chilli crab" => "Chilli_crab-02.jpg",
    "Lala soup" => "Clam_soup.JPG",
    "Beef pho" => "Bowl_of_Meatball_pho.jpg",
    "Banh mi" => "Bánh_mì_thịt_nướng.png",
    "Fresh spring rolls" => "Homemade_spring_rolls_(7010969349).jpg",
    "Bun cha" => "Bún_chả_Vietnamese_food.jpg",
    "Vietnamese coffee" => "Viet-coffee.jpg",
    "Ais kacang" => "Ais_kacang.jpg",
    "Mango bingsu" => "Patbingsu.jpg",
    "Pandan cake" => "Sifon_pandan.JPG",
    "Margherita" => "Neapolitan_pizza_at_Trappica_(48701940197).jpg",
    "Pepperoni" => "Pepperoni_Pizza_(29204589095).jpg",
    "BBQ chicken pizza" => "Pizza-3007395.jpg",
    "Garlic bread" => "Garlicbread.jpg",
    "Braised pork rice" => "Lurou_fan(Taiwanese_cuisine).jpg",
    "Beef noodle soup" => "Lanzhou_La_Mian.jpg",
    "Brown sugar boba" => "Bubble_Tea.png",
    "Nasi goreng kampung" => "Nasi_Goreng_Kampung_(11967588375).jpg",
    "Mee hailam" => "Newton_HokkienMee.JPG",
    "Ayam penyet" => "Ayam_penyet.JPG",
    "Kuey teow soup" => "HofanUpClose.jpg",
    "Roti bakar" => "Kaya_toast_on_a_plate.jpg"
  }.freeze

  FREE_LICENSE = /\A(cc0|public domain|pd|cc by(-sa)? [\d.]+)/i

  # Commons "Artist" fields are free-form wiki text; keep just the name.
  def self.clean_author(raw)
    name = ActionController::Base.helpers.strip_tags(raw.to_s).squish
    name = name[/No machine-readable author provided\. (.+?) assumed/, 1] || name
    name = name.split("derivative work:").last
    name.sub(/\s*\d{1,2}:\d{2}, \d{1,2} \w+ \d{4} \(UTC\)/, "")
        .sub(/\s*\(talk\)|\s*from \(optional\)/, "")
        .sub(/[¡!][^[:alnum:]\s]*\S*\z/, "")
        .squish.presence || "Unknown"
  end

  desc "Clean up author names in db/seeds/photos/credits.json"
  task clean_credits: :environment do
    path = Rails.root.join("db/seeds/photos/credits.json")
    credits = JSON.parse(path.read)
    credits.each_value { |c| c["author"] = clean_author(c["author"]) }
    path.write(JSON.pretty_generate(credits) + "\n")
  end

  desc "Download dish photos from Wikimedia Commons into db/seeds/photos"
  task fetch: :environment do
    $stdout.sync = true
    require "net/http"
    require "json"
    require "vips"

    dir = Rails.root.join("db/seeds/photos")
    FileUtils.mkdir_p(dir)
    credits_path = dir.join("credits.json")
    credits = credits_path.exist? ? JSON.parse(credits_path.read) : {}
    agent = "FoodHuntSeedFetcher/1.0 (demo seed data; Ruby Net::HTTP)"

    get = lambda do |uri|
      5.times do |attempt|
        response = Net::HTTP.start(uri.host, uri.port, use_ssl: true) do |http|
          http.request(Net::HTTP::Get.new(uri, "User-Agent" => agent))
        end
        return response.body if response.is_a?(Net::HTTPSuccess)
        raise "#{uri}: HTTP #{response.code}" unless response.code == "429"

        wait = [ response["Retry-After"].to_i, 5 * 2**attempt ].max
        puts "     rate limited, waiting #{wait}s"
        sleep wait
      end
      raise "#{uri}: still rate limited"
    end
    save = -> { credits_path.write(JSON.pretty_generate(credits.sort.to_h) + "\n") }

    PHOTOS.each do |dish, file|
      slug = dish.parameterize
      target = dir.join("#{slug}.jpg")
      next if target.exist? && credits.key?(slug)

      query = URI("https://commons.wikimedia.org/w/api.php")
      query.query = URI.encode_www_form(action: "query", format: "json", formatversion: 2,
                                        prop: "imageinfo", iiprop: "url|extmetadata",
                                        iiurlwidth: 1280, titles: "File:#{file}")
      info = JSON.parse(get.call(query)).dig("query", "pages", 0, "imageinfo", 0)
      unless info
        puts "skip #{dish}: no such file"
        next
      end

      meta = info["extmetadata"] || {}
      license = meta.dig("LicenseShortName", "value").to_s
      unless license.match?(FREE_LICENSE)
        puts "skip #{dish}: license #{license.inspect}"
        next
      end

      image = Vips::Image.new_from_buffer(get.call(URI(info["thumburl"])), "")
      image = image.flatten(background: [ 255, 255, 255 ]) if image.has_alpha?
      image = image.thumbnail_image(1200, height: 900, crop: :attention)
      File.binwrite(target, image.jpegsave_buffer(Q: 80, strip: true))

      credits[slug] = {
        "dish" => dish,
        "file" => file,
        "source" => info["descriptionurl"],
        "author" => clean_author(meta.dig("Artist", "value")),
        "license" => license,
        "license_url" => meta.dig("LicenseUrl", "value")
      }
      save.call
      puts "ok   #{dish} (#{license})"
      sleep 2 # be polite to Wikimedia
    rescue RuntimeError => e
      puts "fail #{dish}: #{e.message.truncate(120)} (run again to retry)"
    end

    save.call
    puts "#{credits.size} photos in #{dir.relative_path_from(Rails.root)}"
  end
end
