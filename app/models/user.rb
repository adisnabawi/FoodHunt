class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :trackable, :validatable, :lockable
  acts_as_voter

  has_many :recipes, dependent: :destroy
  has_many :visits, dependent: :destroy

  AVATAR_TYPES = %w[image/jpeg image/png image/webp].freeze
  MAX_AVATAR_SIZE = 3.megabytes

  has_one_attached :avatar do |attachable|
    attachable.variant :small, resize_to_fill: [ 96, 96 ], format: :webp
    attachable.variant :large, resize_to_fill: [ 320, 320 ], format: :webp
  end

  normalizes :username, with: ->(name) { name.strip }
  normalizes :name, :location, :favourite_food, with: ->(value) { value.strip.presence }
  normalizes :bio, with: ->(value) { value.strip.presence }

  validates :username, presence: true,
                       length: { in: 3..30 },
                       format: { with: /\A[a-zA-Z0-9_.]+\z/, message: "can only use letters, numbers, dots and underscores" },
                       uniqueness: { case_sensitive: false },
                       if: -> { new_record? || will_save_change_to_username? }

  validates :name, length: { maximum: 50 }
  validates :location, length: { maximum: 60 }
  validates :favourite_food, length: { maximum: 60 }
  validates :bio, length: { maximum: 280 }
  validate :avatar_must_be_a_safe_photo

  def display_name
    name.presence || username
  end

  private

  # No SVG: it can carry scripts.
  def avatar_must_be_a_safe_photo
    return unless avatar.attached?

    errors.add(:avatar, "must be a JPEG, PNG or WebP") unless avatar.content_type.in?(AVATAR_TYPES)
    errors.add(:avatar, "must be smaller than 3 MB") if avatar.byte_size > MAX_AVATAR_SIZE
  end
end
