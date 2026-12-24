class StoreSetting < ApplicationRecord
  DEFAULT_THEME = {
    bg_color: "#FAF7F2",
    surface_color: "#FFFFFF",
    primary_color: "#1F3A2E",
    accent_color: "#C87D6B",
    ink_color: "#1C2B23"
  }.freeze

  HEX_COLOR_REGEX = /\A#[0-9A-Fa-f]{6}\z/

  has_one_attached :logo
  has_many_attached :shop_photos

  validates :store_name, presence: true
  validates :latitude, numericality: { greater_than_or_equal_to: -90, less_than_or_equal_to: 90 }, allow_nil: true
  validates :longitude, numericality: { greater_than_or_equal_to: -180, less_than_or_equal_to: 180 }, allow_nil: true
  validates :bg_color, :surface_color, :primary_color, :accent_color, :ink_color,
            format: { with: HEX_COLOR_REGEX, message: "must be a valid 6-digit hex color (e.g. #FAF7F2)" },
            allow_blank: true

  before_validation :apply_default_theme_colors

  # Returns the singleton store settings record, creating a sensible default if none exists yet.
  def self.current
    first_or_create!(
      store_name: "Atelier Flora",
      tagline: "Bespoke botanical arrangements crafted fresh daily",
      phone_numbers: "+1 (555) 234-5678\n+1 (555) 987-6543",
      address: "142 Botanical Lane, Garden District",
      opening_hours: "Mon – Sat: 8:30 AM – 7:00 PM · Sun: 10:00 AM – 4:00 PM",
      latitude: 9.0192,
      longitude: 38.7525,
      payment_instructions: "Transfer to: Atelier Flora Studio\nBank: Commercial Bank · Acc: 1000-2345-6789\nMobile Money: +1 (555) 234-5678\nPlease attach a screenshot or photo of your payment receipt below."
    )
  end

  def phone_list
    phone_numbers.to_s.split(/[\r\n,;]+/).map(&:strip).reject(&:blank?)
  end

  def coordinates_present?
    latitude.present? && longitude.present?
  end

  def google_maps_embed_url
    return nil unless coordinates_present?

    "https://maps.google.com/maps?q=#{latitude},#{longitude}&z=15&output=embed"
  end

  def google_maps_link_url
    return nil unless coordinates_present?

    "https://www.google.com/maps/search/?api=1&query=#{latitude},#{longitude}"
  end

  private

  def apply_default_theme_colors
    DEFAULT_THEME.each do |attr, default_val|
      self[attr] = default_val if self[attr].blank?
    end
  end
end
