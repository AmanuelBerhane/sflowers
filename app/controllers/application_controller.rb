class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  before_action :set_locale

  helper_method :current_store, :current_admin, :admin_signed_in?

  private

  def set_locale
    if params[:locale].present? && I18n.available_locales.include?(params[:locale].to_sym)
      session[:locale] = params[:locale].to_sym
    end
    I18n.locale = session[:locale]&.to_sym.presence_in(I18n.available_locales) || I18n.default_locale
  end

  def current_store
    @current_store ||= StoreSetting.current
  end

  def current_admin
    @current_admin ||= AdminUser.find_by(id: session[:admin_user_id]) if session[:admin_user_id]
  end

  def admin_signed_in?
    current_admin.present?
  end
end
