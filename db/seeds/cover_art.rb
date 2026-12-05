# Generated cover images for seeded restaurants (no downloaded photos).
require "vips"

module CoverArt
  WIDTH = 1200
  HEIGHT = 900

  PALETTES = [
    [ [ 200, 68, 28 ], [ 242, 179, 61 ] ],   # paprika → saffron
    [ [ 47, 93, 80 ], [ 143, 188, 143 ] ],   # herb
    [ [ 120, 40, 60 ], [ 236, 106, 63 ] ],   # chilli
    [ [ 30, 27, 22 ], [ 120, 90, 60 ] ],     # kopi
    [ [ 34, 76, 120 ], [ 110, 170, 200 ] ],  # sea
    [ [ 150, 90, 20 ], [ 245, 210, 120 ] ]   # turmeric
  ].freeze

  PALETTE_FOR = {
    "Local favourites" => 0, "Desserts" => 0, "Malay" => 1, "Thai" => 1, "Vietnamese" => 1,
    "Chinese" => 2, "Korean" => 2, "Pizza" => 2, "Mamak" => 3, "Western" => 3,
    "Japanese" => 4, "Seafood" => 4, "Taiwanese" => 4, "Indian" => 5, "Middle Eastern" => 5
  }.freeze

  module_function

  def render(title:, label:, seed:)
    rng = Random.new(seed)
    from, to = PALETTES[PALETTE_FOR.fetch(label) { label.sum % PALETTES.size }]

    xy = Vips::Image.xyz(WIDTH, HEIGHT)
    t = ((xy[0] + xy[1]) / (WIDTH + HEIGHT).to_f)
    image = srgb(Vips::Image.bandjoin(3.times.map { |i| (t * (to[i] - from[i])) + from[i] }))

    circles = Vips::Image.black(WIDTH, HEIGHT)
    5.times { circles = circles.draw_circle(255, rng.rand(WIDTH), rng.rand(HEIGHT), rng.rand(90..300), fill: true) }
    image = image.composite2(srgb(circles.new_from_image([ 255, 255, 255 ]).bandjoin(circles * 0.10)), :over).flatten

    image = place_text(image, label, font: "Georgia Bold Italic", size: 130, x: 80, y: 300, alpha: 0.95, max_width: WIDTH - 160)
    image = place_text(image, title, font: "Helvetica Neue Bold", size: 46, x: 84, y: HEIGHT - 190, alpha: 0.9, max_width: WIDTH - 168)
    image = place_text(image, "FOOD HUNT", font: "Helvetica Neue Bold", size: 22, x: 84, y: 90, alpha: 0.7, max_width: 400)

    image.cast(:uchar).jpegsave_buffer(Q: 82, strip: true)
  end

  def place_text(image, text, font:, size:, x:, y:, alpha:, max_width:)
    mask = Vips::Image.text(escape(text), font: "#{font} #{size}", width: max_width, dpi: 72, wrap: :word)
    mask = mask.crop(0, 0, [ mask.width, image.width - x ].min, [ mask.height, image.height - y ].min)
    layer = srgb(mask.new_from_image([ 255, 255, 255 ]).bandjoin(mask * alpha))
    image.composite2(layer, :over, x: x, y: y).flatten
  rescue Vips::Error
    image
  end

  def srgb(image)
    image.cast(:uchar).copy(interpretation: :srgb)
  end

  def escape(text)
    text.to_s.gsub("&", "&amp;").gsub("<", "&lt;").gsub(">", "&gt;")
  end
end
