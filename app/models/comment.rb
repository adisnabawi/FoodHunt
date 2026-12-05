class Comment < ApplicationRecord
  belongs_to :recipe

  validates :user_name, presence: true, length: { maximum: 50 }
  validates :body, presence: true, length: { maximum: 2000 }
end
