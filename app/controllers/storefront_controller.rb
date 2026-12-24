class StorefrontController < ApplicationController
  def index
    @packages = Package.active.ordered.with_attached_image
    @portfolio_items = PortfolioItem.ordered.with_attached_image
    @categories = @portfolio_items.map(&:category).uniq
    @order = Order.new(fulfillment_type: "delivery", payment_method: "pay_later")
  end
end
