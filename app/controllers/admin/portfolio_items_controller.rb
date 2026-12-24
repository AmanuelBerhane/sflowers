module Admin
  class PortfolioItemsController < BaseController
    before_action :set_portfolio_item, only: [ :edit, :update, :destroy ]

    def index
      @portfolio_items = PortfolioItem.ordered.with_attached_image
    end

    def new
      @portfolio_item = PortfolioItem.new
    end

    def create
      @portfolio_item = PortfolioItem.new(portfolio_item_params)
      if @portfolio_item.save
        redirect_to admin_portfolio_items_path, notice: "Portfolio item added."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit; end

    def update
      if @portfolio_item.update(portfolio_item_params)
        redirect_to admin_portfolio_items_path, notice: "Portfolio item updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @portfolio_item.destroy
      redirect_to admin_portfolio_items_path, notice: "Portfolio item removed."
    end

    private

    def set_portfolio_item
      @portfolio_item = PortfolioItem.find(params[:id])
    end

    def portfolio_item_params
      params.require(:portfolio_item).permit(:title, :category, :description, :price, :featured, :position, :image)
    end
  end
end
