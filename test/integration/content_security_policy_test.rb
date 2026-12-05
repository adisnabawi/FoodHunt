require "test_helper"

class ContentSecurityPolicyTest < ActionDispatch::IntegrationTest
  PAGES = {
    "landing page" => -> { root_path },
    "restaurant list" => -> { recipes_path },
    "restaurant page" => -> { recipe_path(recipes(:nasi_lemak)) },
    "sign in" => -> { new_user_session_path }
  }

  test "sends a strict nonce-based policy with no third-party scripts" do
    get root_path
    csp = response.headers["Content-Security-Policy"]
    script_src = csp[/script-src [^;]*/]
    assert_match(/'nonce-[^']+'/, script_src)
    assert_no_match(/'unsafe-inline'|'unsafe-eval'|https:/, script_src)
    assert_match(/frame-src 'none'/, csp)
    assert_match(/object-src 'none'/, csp)
    assert_match(/frame-ancestors 'none'/, csp)
    assert_match(/base-uri 'self'/, csp)
  end

  PAGES.each do |name, path|
    test "every script on the #{name} carries this request's nonce" do
      get instance_exec(&path)
      assert_response :success
      nonce = response.headers["Content-Security-Policy"][/'nonce-([^']+)'/, 1]
      scripts = css_select("script")
      assert scripts.any?, "expected scripts on the #{name}"
      scripts.each do |script|
        assert_equal nonce, script["nonce"], "script without nonce: #{script.to_html.truncate(120)}"
      end
    end
  end

  test "styles come only from our own stylesheets" do
    get root_path
    style_src = response.headers["Content-Security-Policy"][/style-src [^;]*/]
    assert_equal "style-src 'self'", style_src.strip
  end

  PAGES.each do |name, path|
    test "the #{name} has no inline styles" do
      get instance_exec(&path)
      assert_select "[style]", 0
      assert_select "style", 0
    end
  end

  test "nonce changes on every request" do
    get root_path
    first = response.headers["Content-Security-Policy"][/'nonce-([^']+)'/, 1]
    get root_path
    assert_not_equal first, response.headers["Content-Security-Policy"][/'nonce-([^']+)'/, 1]
  end
end
