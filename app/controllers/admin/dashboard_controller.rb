module Admin
  class DashboardController < BaseController
    skip_before_action :require_full_admin, only: [ :index ]

    def index
      @orders_count = Order.count
      @pending_verifications_count = Order.where(payment_status: "pending_verification").count
      @recent_orders = Order.recent.with_attached_receipt_image.limit(12)

      if current_admin.clerk?
        @pickup_orders_count = Order.where(fulfillment_type: "pickup").count
        @pickups_needing_receipt_count = Order.where(fulfillment_type: "pickup", payment_status: "unpaid").count
        @pickup_orders = Order.where(fulfillment_type: "pickup").recent.with_attached_receipt_image.limit(12)
        render :clerk
      else
        @portfolio_count = PortfolioItem.count
        @active_packages_count = Package.active.count
      end
    end
  end
end
