module Geo
  EARTH_RADIUS_M = 6_371_000
  EARTH_RADIUS_KM = 6_371.0
  KM_PER_DEGREE_LAT = 111.32

  # Neighbourhoods offered by the location filter, centred on where the
  # listed restaurants actually are.
  AREAS = {
    "bandar-kinrara" => { name: "Bandar Kinrara", lat: 3.0480, lng: 101.6480 },
    "bukit-jalil" => { name: "Bukit Jalil", lat: 3.0580, lng: 101.6830 },
    "balakong" => { name: "Balakong", lat: 3.0330, lng: 101.7470 },
    "cheras" => { name: "Cheras", lat: 3.0700, lng: 101.7400 },
    "old-klang-road" => { name: "Old Klang Road", lat: 3.0850, lng: 101.6700 },
    "puchong" => { name: "Puchong", lat: 3.0250, lng: 101.6200 },
    "putrajaya" => { name: "Putrajaya", lat: 2.9260, lng: 101.6960 },
    "serdang" => { name: "Serdang", lat: 2.9950, lng: 101.7150 },
    "seri-kembangan" => { name: "Seri Kembangan", lat: 3.0210, lng: 101.7060 },
    "sri-petaling" => { name: "Sri Petaling", lat: 3.0690, lng: 101.6930 },
    "taman-medan" => { name: "Taman Medan", lat: 3.0750, lng: 101.6300 }
  }.sort_by { |_, area| area[:name] }.to_h.freeze

  RADII_KM = [ 1, 3, 5, 10, 20 ].freeze
  DEFAULT_RADIUS_KM = 5

  def self.distance_m(lat1, lng1, lat2, lng2)
    rad = Math::PI / 180
    dlat = (lat2.to_f - lat1.to_f) * rad
    dlng = (lng2.to_f - lng1.to_f) * rad
    a = Math.sin(dlat / 2)**2 + Math.cos(lat1.to_f * rad) * Math.cos(lat2.to_f * rad) * Math.sin(dlng / 2)**2
    2 * EARTH_RADIUS_M * Math.asin(Math.sqrt(a))
  end

  def self.nearest_area(lat, lng)
    AREAS.values.min_by { |area| distance_m(lat, lng, area[:lat], area[:lng]) }
  end

  # A point and radius to filter restaurants by, built from request params:
  # near=<area slug>, or near=me with lat/lng from the browser.
  Filter = Data.define(:key, :label, :lat, :lng, :radius_km) do
    def self.from_params(params)
      radius = params[:radius].to_i
      radius = DEFAULT_RADIUS_KM unless RADII_KM.include?(radius)

      if (area = AREAS[params[:near].to_s])
        new(key: params[:near].to_s, label: area[:name], lat: area[:lat], lng: area[:lng], radius_km: radius)
      elsif params[:near] == "me"
        lat = Float(params[:lat], exception: false)
        lng = Float(params[:lng], exception: false)
        return unless lat&.between?(-90, 90) && lng&.between?(-180, 180)

        new(key: "me", label: "you", lat: lat, lng: lng, radius_km: radius)
      end
    end

    def me? = key == "me"
  end
end
