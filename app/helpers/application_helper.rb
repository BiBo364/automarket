module ApplicationHelper
  include Pagy::Frontend

  SITE_NAME = "AutoMarket".freeze
  DEFAULT_DESCRIPTION = "Buy and sell used cars in Vietnam — verified dealers, price history and price-drop alerts.".freeze

  # 450000000 → "450.000.000 ₫"
  def vnd(amount)
    number_to_currency(amount, unit: "₫", delimiter: ".", separator: ",", precision: 0, format: "%n %u")
  end

  # 450000000 → "450M ₫", 1250000000 → "1.25B ₫" (cards and charts)
  def short_vnd(amount)
    amount = amount.to_i
    if amount >= 1_000_000_000
      "#{number_with_precision(amount / 1_000_000_000.0, precision: 2, strip_insignificant_zeros: true)}B ₫"
    else
      "#{(amount / 1_000_000.0).round}M ₫"
    end
  end

  def km(value)
    "#{number_with_delimiter(value, delimiter: '.')} km"
  end

  # SEO: each page calls `meta title: ..., description: ..., image: ...` and the layout renders the tags.
  def meta(title: nil, description: nil, image: nil, canonical: nil, noindex: false)
    content_for(:meta_title, title) if title
    content_for(:meta_description, description) if description
    content_for(:meta_image, image) if image
    content_for(:meta_canonical, canonical) if canonical
    content_for(:meta_noindex, "1") if noindex
  end

  def page_title
    [ content_for(:meta_title).presence, SITE_NAME ].compact.join(" | ")
  end

  def page_description
    content_for(:meta_description).presence || DEFAULT_DESCRIPTION
  end

  def listing_image_url(listing)
    photo = listing.cover_photo
    photo ? photo.image.url : image_path("car-placeholder.svg")
  end

  def nav_link(label, path, **options)
    active = current_page?(path)
    link_to label, path, class: [ "nav-link", ("active" if active) ], aria: { current: (active ? "page" : nil) },
                         **options
  end

  def status_badge(listing)
    klass = { "published" => "text-bg-success", "sold" => "text-bg-secondary", "draft" => "text-bg-warning" }
    tag.span(listing.status.humanize, class: [ "badge", klass[listing.status] ])
  end
end
