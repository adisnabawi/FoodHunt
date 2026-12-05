class Visit < ApplicationRecord
  belongs_to :user
  belongs_to :recipe

  validates :visited_on, presence: true
  validates :recipe_id, uniqueness: { scope: [ :user_id, :visited_on ], message: "already has your check-in today" }

  scope :this_month, -> { where(created_at: Time.current.all_month) }
end
