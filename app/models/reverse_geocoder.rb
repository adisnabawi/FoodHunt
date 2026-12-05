require "net/http"

# Turns coordinates into a Malaysian state and district using OpenStreetMap's
# Nominatim (https://operations.osmfoundation.org/policies/nominatim/):
# at most one request per second, with an identifying User-Agent.
module ReverseGeocoder
  ENDPOINT = "https://nominatim.openstreetmap.org/reverse".freeze
  USER_AGENT = "FoodHunt/1.0 (restaurant directory)".freeze

  # ISO 3166-2:MY codes, so names are consistent whatever language OSM returns.
  STATES = {
    "MY-01" => "Johor", "MY-02" => "Kedah", "MY-03" => "Kelantan", "MY-04" => "Melaka",
    "MY-05" => "Negeri Sembilan", "MY-06" => "Pahang", "MY-07" => "Penang", "MY-08" => "Perak",
    "MY-09" => "Perlis", "MY-10" => "Selangor", "MY-11" => "Terengganu", "MY-12" => "Sabah",
    "MY-13" => "Sarawak", "MY-14" => "Kuala Lumpur", "MY-15" => "Labuan", "MY-16" => "Putrajaya"
  }.freeze

  module_function

  # => { state: "Selangor", district: "Petaling" }, or nil if unknown.
  def lookup(lat, lng)
    uri = URI(ENDPOINT)
    uri.query = URI.encode_www_form(format: "jsonv2", zoom: 14, lat: lat, lon: lng, "accept-language": "en")
    response = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 5, read_timeout: 10) do |http|
      http.request(Net::HTTP::Get.new(uri, "User-Agent" => USER_AGENT))
    end
    return unless response.is_a?(Net::HTTPSuccess)

    parse(JSON.parse(response.body)["address"] || {})
  rescue Net::OpenTimeout, Net::ReadTimeout, SocketError, JSON::ParserError, Errno::ECONNREFUSED
    nil
  end

  def parse(address)
    state = STATES[address["ISO3166-2-lvl4"]] || address["state"].presence
    return unless state

    # Federal territories have no districts in OSM: use the territory itself.
    # Where a district boundary is missing (e.g. Sepang), the local council's
    # area matches the district.
    district = address["district"].presence || address["county"].presence ||
               (state if address["ISO3166-2-lvl4"].in?(%w[MY-14 MY-15 MY-16])) ||
               council_name(address["city"] || address["town"])
    { state: state, district: district&.delete_prefix("Daerah ")&.strip }
  end

  COUNCIL = /\A(Majlis (Bandaraya|Perbandaran|Daerah) )|( (City|Municipal|District) Council)\z/

  def council_name(name)
    name.to_s.gsub(COUNCIL, "").strip.presence
  end
end
