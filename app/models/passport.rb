class Passport
  LEVELS = [
    { name: "Snacker", min: 0 },
    { name: "Taster", min: 100 },
    { name: "Foodie", min: 300 },
    { name: "Hunter", min: 700 },
    { name: "Legend", min: 1500 }
  ].freeze

  Badge = Data.define(:key, :name, :emoji, :description, :earned)

  WARUNG = %w[%warung% %kedai% %gerai% %restoran% %medan selera%].freeze
  MAMAK = %w[%mamak% %kandar% %roti% %maju% %pelita% %insaf%].freeze

  attr_reader :user

  def self.level_for(points)
    LEVELS.select { |level| points >= level[:min] }.last
  end

  def initialize(user)
    @user = user
  end

  def visits = user.visits

  def points
    @points ||= visits.sum(:points)
  end

  def level_index
    LEVELS.rindex { |level| points >= level[:min] }
  end

  def level = LEVELS[level_index]
  def next_level = LEVELS[level_index + 1]

  def level_progress
    return [ 1, 1 ] unless next_level

    [ points - level[:min], next_level[:min] - level[:min] ]
  end

  def places_count
    @places_count ||= visits.distinct.count(:recipe_id)
  end

  def check_ins_count
    @check_ins_count ||= visits.count
  end

  # Consecutive days with a check-in, ending today or yesterday.
  def streak
    @streak ||= begin
      days = visits.distinct.order(visited_on: :desc).limit(400).pluck(:visited_on)
      today = Time.zone.today
      if days.first.nil? || days.first < today - 1
        0
      else
        days.each_with_index.take_while { |day, i| day == days.first - i }.size
      end
    end
  end

  def badges
    @badges ||= [
      badge(:first_bite, "First Bite", "🍽️", "Check in for the first time", check_ins_count >= 1),
      badge(:explorer, "Explorer", "🧭", "Visit 10 different places", places_count >= 10),
      badge(:cartographer, "Cartographer", "🗺️", "Visit 25 different places", places_count >= 25),
      badge(:warung_warrior, "Warung Warrior", "🍛", "Visit 5 warungs, kedais or restorans", places_matching(WARUNG) >= 5),
      badge(:mamak_master, "Mamak Master", "🫓", "Visit 5 mamak or nasi kandar spots", places_matching(MAMAK) >= 5),
      badge(:regular, "The Regular", "🔁", "Check in at the same place 5 times", max_visits_at_one_place >= 5),
      badge(:on_fire, "On Fire", "🔥", "Check in 3 days in a row", streak >= 3),
      badge(:week_warrior, "Week Warrior", "📅", "Check in 7 days in a row", streak >= 7),
      badge(:trailblazer, "Trailblazer", "🚩", "Be the first hunter to check in somewhere", visits.exists?(trailblazer: true)),
      badge(:on_the_spot, "On the Spot", "📍", "Make 5 location-verified check-ins", visits.where(verified: true).count >= 5),
      badge(:night_owl, "Night Owl", "🦉", "Check in between 10pm and 4am", night_owl?)
    ]
  end

  def earned_badge_keys
    badges.select(&:earned).map(&:key)
  end

  def recent_visits(limit = 12)
    visits.includes(recipe: { image_attachment: :blob }).order(created_at: :desc).limit(limit)
  end

  private

  def badge(key, name, emoji, description, earned)
    Badge.new(key:, name:, emoji:, description:, earned: earned ? true : false)
  end

  def places_matching(patterns)
    visits.joins(:recipe).where(Recipe.arel_table[:title].matches_any(patterns)).distinct.count(:recipe_id)
  end

  def max_visits_at_one_place
    visits.group(:recipe_id).count.values.max.to_i
  end

  def night_owl?
    visits.pluck(:created_at).any? { |t| (h = t.in_time_zone.hour) >= 22 || h < 4 }
  end
end
