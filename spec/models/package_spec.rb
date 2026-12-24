require "rails_helper"

RSpec.describe Package, type: :model do
  def build_package(overrides = {})
    Package.new({
      name: "#{Faker::Adjective.positive.titleize} Bouquet Package",
      description: Faker::Lorem.sentence,
      price: Faker::Commerce.price(range: 500.0..5000.0),
      items_included: "#{Faker::Number.between(from: 6, to: 24)} stems\n#{Faker::Lorem.words(number: 2).join(' ')}\nGift card",
      active: true,
      featured: false
    }.merge(overrides))
  end

  describe "validations" do
    it "is valid with Faker-generated attributes" do
      expect(build_package).to be_valid
    end

    it "requires name and non-negative price" do
      expect(build_package(name: nil)).not_to be_valid
      expect(build_package(price: nil)).not_to be_valid
      expect(build_package(price: -1)).not_to be_valid
    end
  end

  describe "helpers and scopes" do
    it "splits #included_list by lines and strips blanks" do
      pkg = build_package(items_included: "12 Red Roses\n\n  Glass Vase  \nGreeting Card")
      expect(pkg.included_list).to eq([ "12 Red Roses", "Glass Vase", "Greeting Card" ])
    end

    it "formats #display_name in ETB" do
      pkg = build_package(name: "Grand Suite", price: 2500.5)
      expect(pkg.display_name).to eq("Grand Suite (ETB 2500.50)")
    end

    it "filters active packages via .active and orders featured first" do
      Package.delete_all
      hidden = build_package(active: false, featured: true, price: 100)
      normal = build_package(active: true, featured: false, price: 500)
      popular = build_package(active: true, featured: true, price: 1500)
      hidden.save!
      normal.save!
      popular.save!

      expect(Package.active).to contain_exactly(normal, popular)
      expect(Package.active.ordered.first).to eq(popular)
    end
  end
end
