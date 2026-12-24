module Admin
  class BaseController < ApplicationController
    layout "admin"
    before_action :require_admin
    before_action :require_full_admin

    private

    def require_admin
      unless admin_signed_in?
        redirect_to admin_login_path, alert: t("flash.require_admin")
      end
    end

    def require_full_admin
      return if current_admin&.admin?

      redirect_to admin_root_path, alert: t("flash.access_denied")
    end
  end
end
