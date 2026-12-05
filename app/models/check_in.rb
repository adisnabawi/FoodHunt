class CheckIn
  POINTS = {
    check_in: 10,
    new_place: 40,
    trailblazer: 25,
    verified: 15
  }.freeze
  VERIFY_RADIUS_METRES = 250
  DAILY_LIMIT = 8

  Result = Struct.new(:visit, :reasons, :new_badges, :error, keyword_init: true) do
    def ok? = error.nil?
    def points = reasons.sum { |_label, pts| pts }
  end

  def initialize(user:, recipe:, latitude: nil, longitude: nil, at: Time.current)
    @user = user
    @recipe = recipe
    @latitude = Float(latitude, exception: false)
    @longitude = Float(longitude, exception: false)
    @at = at
    @day = at.in_time_zone.to_date
  end

  def call
    error = blocker
    return Result.new(reasons: [], new_badges: [], error: error) if error

    badges_before = Passport.new(@user).earned_badge_keys
    reasons = [ [ "Check-in", POINTS[:check_in] ] ]
    reasons << [ "New discovery", POINTS[:new_place] ] unless @user.visits.exists?(recipe: @recipe)
    trailblazer = !@recipe.visits.exists?
    reasons << [ "Trailblazer: first hunter here", POINTS[:trailblazer] ] if trailblazer
    reasons << [ "Verified on location", POINTS[:verified] ] if verified?

    visit = @user.visits.create!(recipe: @recipe, visited_on: @day, verified: verified?, trailblazer: trailblazer,
                                 points: reasons.sum { |_label, pts| pts }, created_at: @at, updated_at: @at)
    new_badges = Passport.new(@user).badges.select { |b| b.earned && !badges_before.include?(b.key) }
    Result.new(visit: visit, reasons: reasons, new_badges: new_badges)
  rescue ActiveRecord::RecordNotUnique, ActiveRecord::RecordInvalid
    Result.new(reasons: [], new_badges: [], error: "You've already checked in here today. Come back tomorrow!")
  end

  def verified?
    return @verified if defined?(@verified)

    @verified = @recipe.located? && !@latitude.nil? && !@longitude.nil? &&
                Geo.distance_m(@latitude, @longitude, @recipe.latitude, @recipe.longitude) <= VERIFY_RADIUS_METRES
  end

  private

  def blocker
    return "You can't check in at your own restaurant." if @recipe.user_id == @user.id
    return "You've already checked in here today. Come back tomorrow!" if @user.visits.exists?(recipe: @recipe, visited_on: @day)
    "That's #{DAILY_LIMIT} check-ins today. Pace yourself!" if @user.visits.where(visited_on: @day).count >= DAILY_LIMIT
  end
end
