class OrdersController < ApplicationController
  def create
    @order = Order.new(order_params.except(:selected_item))
    assign_orderable(@order, order_params[:selected_item])

    if @order.save
      redirect_to order_path(@order.order_number), notice: t("flash.order_placed")
    else
      @packages = Package.active.ordered.with_attached_image
      @portfolio_items = PortfolioItem.ordered.with_attached_image
      @categories = @portfolio_items.map(&:category).uniq
      flash.now[:alert] = t("flash.order_invalid")
      render "storefront/index", status: :unprocessable_entity
    end
  end

  def show
    @order = Order.find_by!(order_number: params[:id])
  end

  private

  def order_params
    params.require(:order).permit(
      :customer_name,
      :customer_phone,
      :fulfillment_type,
      :delivery_address,
      :selected_item,
      :notes,
      :payment_method,
      :receipt_image
    )
  end

  def assign_orderable(order, selected_item)
    return if selected_item.blank?

    type, id = selected_item.split(":", 2)
    case type
    when "Package"
      order.orderable = Package.active.find_by(id: id)
    when "PortfolioItem"
      order.orderable = PortfolioItem.find_by(id: id)
    end
  end
end
