# No inline code: scripts need this request's nonce (`nonce: true`), and styles
# must live in app/assets/stylesheets/application.css.

s3_origin =
  if ENV["S3_BUCKET"].present?
    "https://#{ENV['S3_BUCKET']}.s3.#{ENV.fetch('S3_REGION', 'ap-southeast-1')}.amazonaws.com"
  else
    "https://*.amazonaws.com"
  end

Rails.application.configure do
  config.content_security_policy do |policy|
    policy.default_src :self
    policy.script_src  :self
    policy.style_src   :self
    policy.font_src    :self, :data
    policy.img_src     :self, :data, :blob, "https://tile.openstreetmap.org", s3_origin
    policy.connect_src :self, "https://nominatim.openstreetmap.org"
    policy.media_src   :none
    policy.frame_src   :none
    policy.object_src  :none
    policy.worker_src  :none
    policy.manifest_src :self
    policy.base_uri    :self
    policy.form_action :self
    policy.frame_ancestors :none
    policy.upgrade_insecure_requests if Rails.env.production?
  end

  config.content_security_policy_nonce_generator = ->(_request) { SecureRandom.base64(16) }
  config.content_security_policy_nonce_directives = %w[script-src]
end
