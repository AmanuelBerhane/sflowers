require "rails_helper"

RSpec.describe StoreSetting, type: :model do
  def build_setting(overrides = {})
    StoreSetting.new({
      store_name: Faker::Company.name,
      tagline: Faker::Lorem.sentence,
      phone_numbers: "#{Faker::PhoneNumber.cell_phone_in_e164}\n#{Faker::PhoneNumber.cell_phone_in_e164}",
      address: Faker::Address.full_address,
      opening_hours: "Mon - Sat: 8:30 AM - 7:00 PM",
      latitude: Faker::Address.latitude.round(6),
      longitude: Faker::Address.longitude.round(6),
      payment_instructions: Faker::Lorem.paragraph
    }.merge(overrides))
  end

  describe "validations" do
    it "is valid with Faker-generated store settings" do
      expect(build_setting).to be_valid
    end

    it "requires store_name" do
      expect(build_setting(store_name: "")).not_to be_valid
    end

    it "validates latitude and longitude bounds" do
      expect(build_setting(latitude: 95)).not_to be_valid
      expect(build_setting(latitude: -95)).not_to be_valid
      expect(build_setting(longitude: 185)).not_to be_valid
      expect(build_setting(longitude: -185)).not_to be_valid
    end

    it "validates hex color format for theme colors and applies defaults when blank" do
      setting = build_setting(bg_color: "", primary_color: "#2A4D3E", accent_color: "#D96B52")
      expect(setting).to be_valid
      expect(setting.bg_color).to eq(StoreSetting::DEFAULT_THEME[:bg_color])

      bad_color = build_setting(primary_color: "not-hex")
      expect(bad_color).not_to be_valid
    end
  end

  describe "helper methods" do
    it "parses #phone_list across newlines, commas, and semicolons" do
      p1 = Faker::PhoneNumber.cell_phone_in_e164
      p2 = Faker::PhoneNumber.cell_phone_in_e164
      p3 = Faker::PhoneNumber.cell_phone_in_e164
      setting = build_setting(phone_numbers: "#{p1}, #{p2}\n; #{p3}")
      expect(setting.phone_list).to eq([ p1, p2, p3 ])
    end

    it "generates Google Maps embed and link URLs when coordinates are present" do
      lat = 9.0192
      lng = 38.7525
      setting = build_setting(latitude: lat, longitude: lng)

      expect(setting.coordinates_present?).to be true
      expect(setting.google_maps_embed_url).to include("q=#{lat},#{lng}")
      expect(setting.google_maps_link_url).to include("query=#{lat},#{lng}")

      empty_coords = build_setting(latitude: nil, longitude: nil)
      expect(empty_coords.coordinates_present?).to be false
      expect(empty_coords.google_maps_embed_url).to be_nil
    end

    it "creates or returns the singleton record via .current" do
      StoreSetting.delete_all
      current = StoreSetting.current
      expect(current).to be_persisted
      expect(StoreSetting.current.id).to eq(current.id)
    end

    it "supports attaching a logo and multiple shop_photos" do
      setting = build_setting
      setting.save!

      setting.logo.attach(io: StringIO.new("<svg/>"), filename: "logo.svg", content_type: "image/svg+xml")
      setting.shop_photos.attach(
        [
          { io: StringIO.new("<svg/>"), filename: "shop1.svg", content_type: "image/svg+xml" },
          { io: StringIO.new("<svg/>"), filename: "shop2.svg", content_type: "image/svg+xml" }
        ]
      )

      expect(setting.logo).to be_attached
      expect(setting.shop_photos.count).to eq(2)
    end
  end
end
