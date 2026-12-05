# Be sure to restart your server when you modify this file.

# Content Security Policy
# https://guides.rubyonrails.org/security.html#content-security-policy-header
#
# Only our own scripts may run, and only <script> tags that carry this
# request's nonce. Add `nonce: true` to javascript_include_tag /
# javascript_tag, or `nonce="<%= content_security_policy_nonce %>"` to a plain
# <script> tag. No third-party scripts, no eval, no inline event handlers.
#
# External services the pages use:
# - OpenStreetMap tiles: tile.openstreetmap.org (img-src)
# - OpenStreetMap place search: nominatim.openstreetmap.org (connect-src)
# - Google Fonts on the landing page (style-src / font-src)
# - Restaurant photos on S3 in production (img-src)

Rails.application.configure do
  config.content_security_policy do |policy|
    policy.default_src :self
    policy.script_src  :self
    policy.style_src   :self, :unsafe_inline, "https://fonts.googleapis.com"
    policy.font_src    :self, :data, "https://fonts.gstatic.com"
    policy.img_src     :self, :data, :blob, "https://tile.openstreetmap.org", "https://*.amazonaws.com"
    policy.connect_src :self, "https://nominatim.openstreetmap.org"
    policy.frame_src   :none
    policy.object_src  :none
    policy.base_uri    :self
    policy.form_action :self
    policy.frame_ancestors :self
    policy.upgrade_insecure_requests if Rails.env.production?
  end

  # A fresh random nonce for every request.
  config.content_security_policy_nonce_generator = ->(_request) { SecureRandom.base64(16) }
  # Only scripts get a nonce. Adding one to style-src would switch off
  # 'unsafe-inline' for styles, which the views' style="" attributes rely on.
  config.content_security_policy_nonce_directives = %w[script-src]
end
