module Admin
  class PackagesController < BaseController
    before_action :set_package, only: [ :edit, :update, :destroy ]

    def index
      @packages = Package.ordered.with_attached_image
    end

    def new
      @package = Package.new(active: true)
    end

    def create
      @package = Package.new(package_params)
      if @package.save
        redirect_to admin_packages_path, notice: "Package created."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit; end

    def update
      if @package.update(package_params)
        redirect_to admin_packages_path, notice: "Package updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @package.destroy
      redirect_to admin_packages_path, notice: "Package deleted."
    end

    private

    def set_package
      @package = Package.find(params[:id])
    end

    def package_params
      params.require(:package).permit(:name, :description, :price, :items_included, :active, :featured, :image)
    end
  end
end
