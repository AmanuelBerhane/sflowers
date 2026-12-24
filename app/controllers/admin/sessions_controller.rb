module Admin
  class SessionsController < ApplicationController
    layout "application"

    def new
      redirect_to admin_root_path if admin_signed_in?
    end

    def create
      identifier = params[:login].presence || params[:email]
      admin = AdminUser.find_by_login(identifier)

      if admin&.authenticate(params[:password].to_s)
        saved_locale = session[:locale]
        reset_session
        session[:locale] = saved_locale if saved_locale.present?
        session[:admin_user_id] = admin.id
        redirect_to admin_root_path, notice: t("flash.welcome_admin", name: admin.name)
      else
        flash.now[:alert] = t("flash.invalid_login")
        render :new, status: :unprocessable_entity
      end
    end

    def destroy
      saved_locale = session[:locale]
      reset_session
      session[:locale] = saved_locale if saved_locale.present?
      redirect_to admin_login_path, notice: t("flash.signed_out")
    end
  end
end
