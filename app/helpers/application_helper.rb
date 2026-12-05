module ApplicationHelper
  ICONS = {
    utensils: '<path d="M3 2v7c0 1.1.9 2 2 2h4a2 2 0 0 0 2-2V2"/><path d="M7 2v20"/><path d="M21 15V2a5 5 0 0 0-5 5v6c0 1.1.9 2 2 2h3Zm0 0v7"/>',
    search: '<circle cx="11" cy="11" r="7"/><path d="m21 21-4.3-4.3"/>',
    plus: '<path d="M12 5v14M5 12h14"/>',
    menu: '<path d="M4 6h16M4 12h16M4 18h16"/>',
    close: '<path d="M18 6 6 18M6 6l12 12"/>',
    heart: '<path d="M19 14c1.49-1.46 3-3.21 3-5.5A5.5 5.5 0 0 0 16.5 3c-1.76 0-3 .5-4.5 2-1.5-1.5-2.74-2-4.5-2A5.5 5.5 0 0 0 2 8.5c0 2.3 1.5 4.05 3 5.5l7 7Z"/>',
    pin: '<path d="M20 10c0 6-8 12-8 12s-8-6-8-12a8 8 0 0 1 16 0Z"/><circle cx="12" cy="10" r="3"/>',
    message: '<path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/>',
    arrow_left: '<path d="M19 12H5M12 19l-7-7 7-7"/>',
    arrow_right: '<path d="M5 12h14M12 5l7 7-7 7"/>',
    arrow_down: '<path d="M12 5v14M19 12l-7 7-7-7"/>',
    edit: '<path d="M12 20h9"/><path d="M16.5 3.5a2.12 2.12 0 0 1 3 3L7 19l-4 1 1-4Z"/>',
    trash: '<path d="M3 6h18M8 6V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2M19 6l-1 14a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2L5 6"/>',
    log_in: '<path d="M15 3h4a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-4M10 17l5-5-5-5M15 12H3"/>',
    log_out: '<path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4M16 17l5-5-5-5M21 12H9"/>',
    user: '<circle cx="12" cy="8" r="4"/><path d="M4 21a8 8 0 0 1 16 0"/>',
    image: '<rect x="3" y="3" width="18" height="18" rx="2"/><circle cx="9" cy="9" r="2"/><path d="m21 15-5-5L5 21"/>',
    check: '<path d="M20 6 9 17l-5-5"/>',
    calendar: '<rect x="3" y="4" width="18" height="18" rx="2"/><path d="M16 2v4M8 2v4M3 10h18"/>',
    sparkles: '<path d="M12 3l1.9 5.1L19 10l-5.1 1.9L12 17l-1.9-5.1L5 10l5.1-1.9Z"/><path d="M19 3v4M17 5h4M5 17v4M3 19h4"/>',
    store: '<path d="M3 9 4.5 4h15L21 9"/><path d="M4 9v11h16V9"/><path d="M3 9a3 3 0 0 0 6 0 3 3 0 0 0 6 0 3 3 0 0 0 6 0"/><path d="M10 20v-5h4v5"/>',
    mail: '<rect x="2" y="4" width="20" height="16" rx="2"/><path d="m22 7-10 6L2 7"/>',
    github: '<path d="M15 22v-4a4.8 4.8 0 0 0-1-3.5c3 0 6-2 6-5.5.08-1.25-.27-2.48-1-3.5.28-1.15.28-2.35 0-3.5 0 0-1 0-3 1.5-2.64-.5-5.36-.5-8 0C6 2 5 2 5 2c-.3 1.15-.3 2.35 0 3.5A5.4 5.4 0 0 0 4 9c0 3.5 3 5.5 6 5.5-.39.49-.68 1.05-.85 1.65S8.93 17.38 9 18v4"/><path d="M9 18c-4.51 2-5-2-7-2"/>',
    twitter: '<path d="M4 4l16 16M20 4 4 20"/>',
    linkedin: '<path d="M16 8a6 6 0 0 1 6 6v7h-4v-7a2 2 0 0 0-4 0v7h-4v-7a6 6 0 0 1 6-6Z"/><rect x="2" y="9" width="4" height="12"/><circle cx="4" cy="4" r="2"/>',
    facebook: '<path d="M18 2h-3a5 5 0 0 0-5 5v3H7v4h3v8h4v-8h3l1-4h-4V7a1 1 0 0 1 1-1h3z"/>'
  }.freeze

  def icon(name, css_class: nil, label: nil)
    paths = ICONS.fetch(name.to_sym)
    attrs = { xmlns: "http://www.w3.org/2000/svg", viewBox: "0 0 24 24", fill: "none", stroke: "currentColor",
              "stroke-width": 2, "stroke-linecap": "round", "stroke-linejoin": "round",
              class: [ "icon", css_class ].compact.join(" ") }
    attrs.merge!(label ? { role: "img", "aria-label": label } : { "aria-hidden": true, focusable: false })
    content_tag(:svg, paths.html_safe, attrs) # rubocop:disable Rails/OutputSafety
  end

  def page_title
    base = "Food Hunt"
    content_for?(:title) ? "#{content_for(:title)} · #{base}" : "#{base} · Discover new places to eat"
  end

  def initials(name)
    name.to_s.split(/[^[:alnum:]]+/).reject(&:empty?).first(2).map { |part| part[0] }.join.upcase.presence || "?"
  end

  # Profile photo if the user uploaded one, otherwise their initials.
  def avatar_for(user, size: :small, css_class: nil)
    classes = [ "avatar", css_class ].compact.join(" ")
    if user&.avatar&.attached?
      image_tag user.avatar.variant(size), alt: "", class: "#{classes} avatar--photo", loading: "lazy"
    else
      content_tag(:span, initials(user&.display_name), class: classes, "aria-hidden": true)
    end
  end

  def nav_link(label, path, **options)
    current = current_page?(path)
    link_to label, path, **options, class: [ "nav-link", options[:class], ("is-active" if current) ].compact.join(" "),
                                    "aria-current": (current ? "page" : nil)
  end

  FLASH_ROLES = { "alert" => "alert", "error" => "alert" }.freeze

  def flash_role(type)
    FLASH_ROLES.fetch(type.to_s, "status")
  end
end
