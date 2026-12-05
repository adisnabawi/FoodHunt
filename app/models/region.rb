# States and districts that have restaurants, for filtering and rankings.
# Both come from each restaurant's coordinates (see ReverseGeocoder).
class Region
  Stat = Data.define(:name, :state, :restaurants, :likes, :check_ins, :top) do
    # "Good food": people liked it or went there.
    def score = likes + check_ins
    def per_restaurant = restaurants.zero? ? 0 : (score.to_f / restaurants).round(1)
    def slug = name.parameterize
  end

  LIKES = <<~SQL.squish.freeze
    (SELECT COUNT(*) FROM votes WHERE votes.votable_type = 'Recipe'
      AND votes.votable_id = recipes.id AND votes.vote_flag = TRUE AND votes.vote_scope IS NULL)
  SQL
  CHECK_INS = "(SELECT COUNT(*) FROM visits WHERE visits.recipe_id = recipes.id)".freeze

  class << self
    # { "Selangor" => ["Hulu Langat", "Petaling"], ... } sorted by name.
    def tree
      Recipe.where.not(state: nil).distinct.pluck(:state, :district)
            .group_by(&:first)
            .transform_values { |pairs| pairs.filter_map(&:last).uniq.sort }
            .sort.to_h
    end

    # Turns ?state=selangor&district=petaling into names, ignoring unknowns.
    def resolve(state_slug, district_slug)
      state = tree.keys.find { |name| name.parameterize == state_slug.to_s }
      return [ nil, nil ] unless state

      [ state, tree[state].find { |name| name.parameterize == district_slug.to_s } ]
    end

    def rank_states = rank(:state)
    def rank_districts = rank(:district)

    private

    def rank(level)
      rows = Recipe.where.not(level => nil)
                   .select(:id, :title, :state, :district, "#{LIKES} AS likes_count", "#{CHECK_INS} AS check_ins_count")
                   .to_a
      rows.group_by { |r| [ r.state, (r.district if level == :district) ] }.map do |(state, district), recipes|
        top = recipes.max_by { |r| [ r.likes_count + r.check_ins_count, r.likes_count ] }
        Stat.new(name: district || state, state: state, restaurants: recipes.size,
                 likes: recipes.sum(&:likes_count), check_ins: recipes.sum(&:check_ins_count), top: top)
      end.sort_by { |stat| [ -stat.score, -stat.restaurants, stat.name ] }
    end
  end
end
