module Admin
  class AdminUsersController < BaseController
    def index
      @admin_users = AdminUser.order(role: :asc, created_at: :desc)
    end

    def new
      @admin_user = AdminUser.new(role: "clerk")
    end

    def create
      @admin_user = AdminUser.new(admin_user_params)
      requested_role = params.dig(:admin_user, :role).to_s
      @admin_user.role = AdminUser::ROLES.include?(requested_role) ? requested_role : "clerk"
      if @admin_user.save
        redirect_to admin_admin_users_path, notice: t("flash.user_created", name: @admin_user.name)
      else
        render :new, status: :unprocessable_entity
      end
    end

    def destroy
      @admin_user = AdminUser.find(params[:id])

      if @admin_user == current_admin
        redirect_to admin_admin_users_path, alert: t("flash.cannot_delete_self")
      elsif @admin_user.admin? && AdminUser.where(role: "admin").count <= 1
        redirect_to admin_admin_users_path, alert: t("flash.cannot_delete_last_admin")
      else
        @admin_user.destroy
        redirect_to admin_admin_users_path, notice: t("flash.user_removed")
      end
    end

    private

    def admin_user_params
      params.require(:admin_user).permit(:name, :username, :email, :password, :password_confirmation)
    end
  end
end
