require "test_helper"

class ProfilesTest < ActionDispatch::IntegrationTest
  setup do
    @alice = users(:alice)
    @bob = users(:bob)
  end

  test "anyone can view a hunter's profile" do
    get hunter_path("ALICE")
    assert_response :success
    assert_select "h1.profile-card__name", "alice"
    assert_select "a[href=?]", edit_profile_path, count: 0
  end

  test "unknown hunter is a 404" do
    get hunter_path("nobody-here")
    assert_response :not_found
  end

  test "owner sees edit link on their profile" do
    sign_in @alice
    get hunter_path(@alice.username)
    assert_select "a[href=?]", edit_profile_path
  end

  test "editing requires sign in" do
    get edit_profile_path
    assert_redirected_to new_user_session_path
  end

  test "updates profile without the current password" do
    sign_in @alice
    patch profile_path, params: { user: { name: "Alice Tan", bio: "Nasi lemak every morning", location: "Seri Kembangan",
                                          favourite_food: "Roti canai", username: "alice.tan",
                                          avatar: fixture_file_upload("food.png", "image/png") } }
    assert_redirected_to hunter_path("alice.tan")

    @alice.reload
    assert_equal "Alice Tan", @alice.name
    assert_equal "alice.tan", @alice.username
    assert @alice.avatar.attached?

    follow_redirect!
    assert_select "h1.profile-card__name", "Alice Tan"
    assert_select ".profile-card__bio", /Nasi lemak/
  end

  test "can remove the avatar" do
    @alice.avatar.attach(io: file_fixture("food.png").open, filename: "food.png", content_type: "image/png")
    sign_in @alice
    patch profile_path, params: { user: { username: "alice", remove_avatar: "1" } }
    assert_not @alice.reload.avatar.attached?
  end

  test "rejects a taken username and does not touch email or password" do
    sign_in @alice
    patch profile_path, params: { user: { username: "BOB", email: "evil@example.com" } }
    assert_response :unprocessable_entity
    assert_equal "alice", @alice.reload.username
    assert_equal "alice@example.com", @alice.email
  end

  test "rejects non-image avatars" do
    sign_in @alice
    svg = Rack::Test::UploadedFile.new(StringIO.new("<svg/>"), "image/svg+xml", original_filename: "x.svg")
    patch profile_path, params: { user: { username: "alice", avatar: svg } }
    assert_response :unprocessable_entity
    assert_not @alice.reload.avatar.attached?
  end
end
