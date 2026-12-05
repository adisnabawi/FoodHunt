class Recipe < ApplicationRecord
  belongs_to :user
  acts_as_votable

  has_many :ingredients, dependent: :destroy
  has_many :directions, dependent: :destroy
  has_many :comments, dependent: :destroy

  has_one_attached :image do |attachable|
    attachable.variant :medium, resize_to_fill: [ 400, 400 ]
  end

  accepts_nested_attributes_for :ingredients,
                                reject_if: proc { |attributes| attributes["name"].blank? },
                                allow_destroy: true
  accepts_nested_attributes_for :directions,
                                reject_if: proc { |attributes| attributes["step"].blank? },
                                allow_destroy: true

  validates :title, :description, :image, presence: true
  validate :image_must_be_an_image

  def self.search(query)
    where("description || title LIKE ?", "%#{sanitize_sql_like(query)}%")
  end

  private

  def image_must_be_an_image
    if image.attached? && !image.content_type.to_s.start_with?("image/")
      errors.add(:image, "must be an image")
    end
  end
end
