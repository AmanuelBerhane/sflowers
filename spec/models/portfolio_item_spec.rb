require "rails_helper"

RSpec.describe PortfolioItem, type: :model do
  def build_item(overrides = {})
    PortfolioItem.new({
      title: "#{Faker::Color.color_name.titleize} #{Faker::Lorem.words(number: 2).join(' ').titleize}",
      category: PortfolioItem::CATEGORIES.sample,
      description: Faker::Lorem.sentence,
      featured: [ true, false ].sample,
      position: Faker::Number.between(from: 1, to: 20)
    }.merge(overrides))
  end

  describe "validations" do
    it "is valid with Faker-generated attributes" do
      expect(build_item).to be_valid
    end

    it "requires title and category" do
      expect(build_item(title: nil)).not_to be_valid
      expect(build_item(category: nil)).not_to be_valid
    end

    it "rejects negative prices when price is provided" do
      expect(build_item(price: -10)).not_to be_valid
      expect(build_item(price: nil)).to be_valid
    end
  end

  describe "scopes and display" do
    it "returns title without price in #display_name" do
      item = build_item(title: "Royal Orchid Arrangement", price: 1200)
      expect(item.display_name).to eq("Royal Orchid Arrangement")
    end

    it "orders featured items first and then by position via .ordered" do
      PortfolioItem.delete_all
      regular = build_item(featured: false, position: 1)
      featured = build_item(featured: true, position: 5)
      regular.save!
      featured.save!

      expect(PortfolioItem.ordered.first).to eq(featured)
      expect(PortfolioItem.featured).to eq([ featured ])
    end

    it "supports attaching a portfolio image" do
      item = build_item
      item.image.attach(io: StringIO.new("<svg/>"), filename: "bloom.svg", content_type: "image/svg+xml")
      item.save!
      expect(item.image).to be_attached
    end
  end
end
