require "rails_helper"

RSpec.describe Order, type: :model do
  let(:package) { Package.create!(name: "#{Faker::Adjective.positive.titleize} Package", price: 1200.00, active: true) }
  let(:portfolio_item) { PortfolioItem.create!(title: Faker::Lorem.words(number: 3).join(" ").titleize, category: "Bouquets") }

  def receipt_blob
    { io: StringIO.new("<svg xmlns='http://www.w3.org/2000/svg'/>"), filename: "receipt.svg", content_type: "image/svg+xml" }
  end

  def build_order(overrides = {})
    Order.new({
      orderable: package,
      customer_name: Faker::Name.name,
      customer_phone: Faker::PhoneNumber.cell_phone_in_e164,
      fulfillment_type: "pickup",
      payment_method: "pay_later",
      notes: Faker::Lorem.sentence
    }.merge(overrides))
  end

  describe "validations" do
    it "is valid for pickup + pay_later with Faker data" do
      order = build_order
      expect(order).to be_valid
    end

    it "requires customer_name and customer_phone" do
      expect(build_order(customer_name: nil)).not_to be_valid
      expect(build_order(customer_phone: nil)).not_to be_valid
    end

    it "requires delivery_address when fulfillment_type is delivery" do
      order = build_order(fulfillment_type: "delivery", delivery_address: nil)
      expect(order).not_to be_valid
      expect(order.errors[:delivery_address]).to be_present

      order.delivery_address = Faker::Address.full_address
      expect(order).to be_valid
    end

    it "requires receipt_image when payment_method is pay_now" do
      order = build_order(payment_method: "pay_now")
      expect(order).not_to be_valid
      expect(order.errors[:receipt_image]).to be_present

      order.receipt_image.attach(receipt_blob)
      expect(order).to be_valid
    end

    it "validates fulfillment_type, payment_method, and quantity" do
      expect(build_order(fulfillment_type: "drone")).not_to be_valid
      expect(build_order(payment_method: "crypto")).not_to be_valid
      expect(build_order(quantity: 0)).not_to be_valid
    end
  end

  describe "defaults and calculations" do
    it "generates unique order_number, defaults quantity to 1, and calculates total_price" do
      order = build_order
      order.save!

      expect(order.order_number).to match(/\AFLW-\d{8}-[A-Z0-9]{4}\z/)
      expect(order.quantity).to eq(1)
      expect(order.order_status).to eq("pending")
      expect(order.payment_status).to eq("unpaid")
      expect(order.total_price.to_f).to eq(1200.00)
    end

    it "sets payment_status to pending_verification when pay_now is chosen" do
      order = build_order(payment_method: "pay_now", receipt_image: receipt_blob)
      order.save!
      expect(order.payment_status).to eq("pending_verification")
    end

    it "returns #item_title for both Package and PortfolioItem orderables" do
      pkg_order = build_order(orderable: package)
      port_order = build_order(orderable: portfolio_item)

      expect(pkg_order.item_title).to eq(package.name)
      expect(port_order.item_title).to eq(portfolio_item.title)
    end
  end

  describe "payment verification workflow" do
    it "verifies payment and confirms pending orders via #verify_payment!" do
      order = build_order(payment_method: "pay_now", receipt_image: receipt_blob)
      order.save!

      order.verify_payment!
      expect(order.payment_status).to eq("verified")
      expect(order.order_status).to eq("confirmed")
      expect(order.verified_at).to be_present
    end

    it "rejects payment and clears verified_at via #reject_payment!" do
      order = build_order(payment_method: "pay_now", receipt_image: receipt_blob)
      order.save!
      order.verify_payment!

      order.reject_payment!
      expect(order.payment_status).to eq("rejected")
      expect(order.verified_at).to be_nil
    end
  end
end
