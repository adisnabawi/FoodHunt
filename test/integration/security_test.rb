require "test_helper"

class SecurityTest < ActionDispatch::IntegrationTest
  test "secret and dot files are never served" do
    %w[/.env /.env.example /.git/config /config/database.yml /config/master.key /Gemfile].each do |path|
      get path
      assert_includes [ 404 ], response.status, "#{path} should not be served"
    end
  end

  test "sends hardening headers" do
    get root_path
    assert_equal "same-origin", response.headers["Cross-Origin-Opener-Policy"]
    assert_equal "nosniff", response.headers["X-Content-Type-Options"]
    assert_equal "strict-origin-when-cross-origin", response.headers["Referrer-Policy"]
    assert_match(/camera=\(\)/, response.headers["Permissions-Policy"].to_s)
  end

  test "accounts lock after repeated failed sign-ins" do
    user = users(:alice)
    10.times { post user_session_path, params: { user: { email: user.email, password: "wrong-password" } } }
    assert user.reload.access_locked?

    post user_session_path, params: { user: { email: user.email, password: "password123" } }
    get new_recipe_path
    assert_redirected_to new_user_session_path
  end

  test "sign-up requires a strong password and a clean, unique username" do
    assert_no_difference "User.count" do
      post user_registration_path, params: { user: { username: "bob", email: "new@example.com",
                                                     password: "short", password_confirmation: "short" } }
    end
    assert_no_difference "User.count" do
      post user_registration_path, params: { user: { username: "<script>", email: "new@example.com",
                                                     password: "a long enough passphrase", password_confirmation: "a long enough passphrase" } }
    end
    assert_difference "User.count", 1 do
      post user_registration_path, params: { user: { username: "new_hunter", email: "new@example.com",
                                                     password: "a long enough passphrase", password_confirmation: "a long enough passphrase" } }
    end
  end
end
