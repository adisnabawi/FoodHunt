class Recipe < ApplicationRecord
  IMAGE_TYPES = %w[image/jpeg image/png image/webp image/gif].freeze
  MAX_IMAGE_SIZE = 5.megabytes

  belongs_to :user
  acts_as_votable

  has_many :ingredients, dependent: :destroy
  has_many :directions, dependent: :destroy
  has_many :comments, dependent: :destroy
  has_many :visits, dependent: :destroy

  has_one_attached :image do |attachable|
    attachable.variant :thumb, resize_to_fill: [ 640, 480 ], format: :webp
    attachable.variant :medium, resize_to_fill: [ 1200, 900 ], format: :webp
  end

  accepts_nested_attributes_for :ingredients,
                                reject_if: proc { |attributes| attributes["name"].blank? },
                                allow_destroy: true
  accepts_nested_attributes_for :directions,
                                reject_if: proc { |attributes| attributes["step"].blank? },
                                allow_destroy: true

  validates :title, presence: true, length: { maximum: 120 }
  validates :description, presence: true, length: { maximum: 2000 }
  validates :image, presence: true
  validates :latitude, numericality: { in: -90..90 }, allow_nil: true
  validates :longitude, numericality: { in: -180..180 }, allow_nil: true
  validate :image_must_be_a_safe_photo

  # State and district follow the coordinates.
  before_save :clear_region, if: -> { (will_save_change_to_latitude? || will_save_change_to_longitude?) && !will_save_change_to_state? }
  after_commit :locate_region, if: -> { located? && state.nil? && (saved_change_to_latitude? || saved_change_to_longitude?) }

  def self.in_region(state, district = nil)
    district ? where(state: state, district: district) : where(state: state)
  end

  def self.search(query)
    pattern = "%#{sanitize_sql_like(query.to_s.strip)}%"
    where(arel_table[:title].matches(pattern)).or(where(arel_table[:description].matches(pattern)))
  end

  # Restaurants within radius_km of a point, nearest first, each with a
  # distance_km attribute. A bounding box narrows the rows before the
  # haversine check.
  def self.within(lat, lng, radius_km)
    lat, lng, radius_km = Float(lat), Float(lng), Float(radius_km)
    dlat = radius_km / Geo::KM_PER_DEGREE_LAT
    dlng = radius_km / (Geo::KM_PER_DEGREE_LAT * [ Math.cos(lat * Math::PI / 180), 0.01 ].max)
    distance = sanitize_sql_array([ <<~SQL.squish, { r: Geo::EARTH_RADIUS_KM, lat: lat, lng: lng } ])
      (2 * :r * ASIN(LEAST(1, SQRT(
        POWER(SIN(RADIANS(recipes.latitude - :lat) / 2), 2) +
        COS(RADIANS(:lat)) * COS(RADIANS(recipes.latitude)) *
        POWER(SIN(RADIANS(recipes.longitude - :lng) / 2), 2)))))
    SQL

    where(latitude: (lat - dlat)..(lat + dlat), longitude: (lng - dlng)..(lng + dlng))
      .where("#{distance} <= ?", radius_km)
      .select("recipes.*", "#{distance} AS distance_km")
      .order(Arel.sql("distance_km"))
  end

  def distance_km
    has_attribute?(:distance_km) ? self[:distance_km]&.to_f : nil
  end

  def located?
    latitude.present? && longitude.present?
  end

  private

  def clear_region
    self.state = nil
    self.district = nil
  end

  def locate_region
    ReverseGeocodeJob.perform_later(self)
  end

  # No SVG: it can carry scripts.
  def image_must_be_a_safe_photo
    return unless image.attached?

    errors.add(:image, "must be a JPEG, PNG, WebP or GIF") unless image.content_type.in?(IMAGE_TYPES)
    errors.add(:image, "must be smaller than 5 MB") if image.byte_size > MAX_IMAGE_SIZE
  end
end
