module Admin
  class OrdersController < BaseController
    skip_before_action :require_full_admin, only: [ :index, :show, :attach_receipt ]
    before_action :set_order, only: [ :show, :update, :destroy, :verify_payment, :reject_payment, :attach_receipt ]

    def index
      @orders = Order.recent.with_attached_receipt_image
      @orders = @orders.where(payment_status: params[:payment_status]) if params[:payment_status].present?
      @orders = @orders.where(order_status: params[:order_status]) if params[:order_status].present?
    end

    def show; end

    def update
      if @order.update(order_params)
        redirect_back fallback_location: admin_orders_path, notice: t("flash.order_updated")
      else
        redirect_back fallback_location: admin_orders_path, alert: t("flash.order_update_failed")
      end
    end

    def verify_payment
      @order.verify_payment!
      redirect_back fallback_location: admin_orders_path, notice: t("flash.payment_verified", order_number: @order.order_number)
    end

    def reject_payment
      @order.reject_payment!
      redirect_back fallback_location: admin_orders_path, alert: t("flash.payment_rejected", order_number: @order.order_number)
    end

    def attach_receipt
      unless @order.fulfillment_type == "pickup"
        redirect_back fallback_location: admin_order_path(@order), alert: t("flash.pickup_only_receipt")
        return
      end

      receipt = params.dig(:order, :receipt_image)
      if receipt.blank?
        redirect_back fallback_location: admin_order_path(@order), alert: t("flash.receipt_required")
        return
      end

      @order.receipt_image.attach(receipt)
      if @order.payment_status == "unpaid" || @order.payment_status == "rejected"
        @order.update!(payment_status: "pending_verification")
      end

      redirect_back fallback_location: admin_order_path(@order), notice: t("flash.receipt_attached", order_number: @order.order_number)
    end

    def destroy
      @order.destroy
      redirect_to admin_orders_path, notice: t("flash.order_deleted")
    end

    private

    def set_order
      @order = Order.find(params[:id])
    end

    def order_params
      params.require(:order).permit(:order_status, :payment_status)
    end
  end
end
