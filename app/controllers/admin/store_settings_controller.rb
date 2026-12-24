module Admin
  class StoreSettingsController < BaseController
    def edit
      @store_setting = StoreSetting.current
    end

    def update
      @store_setting = StoreSetting.current
      new_photos = Array(params.dig(:store_setting, :shop_photos)).reject(&:blank?)

      if @store_setting.update(store_setting_params)
        @store_setting.shop_photos.attach(new_photos) if new_photos.any?
        redirect_to edit_admin_store_setting_path, notice: t("flash.settings_updated")
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def remove_shop_photo
      @store_setting = StoreSetting.current
      attachment = @store_setting.shop_photos.find_by(id: params[:attachment_id])
      attachment&.purge
      redirect_to edit_admin_store_setting_path, notice: t("flash.shop_photo_removed")
    end

    private

    def store_setting_params
      params.require(:store_setting).permit(
        :store_name,
        :tagline,
        :phone_numbers,
        :address,
        :opening_hours,
        :latitude,
        :longitude,
        :payment_instructions,
        :logo,
        :bg_color,
        :surface_color,
        :primary_color,
        :accent_color,
        :ink_color
      )
    end
  end
end
