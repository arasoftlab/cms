class Admin::BaseController < ApplicationController
  before_action :authenticate_admin!
  layout "admin"

  private

  def require_admin!
    redirect_to admin_root_path, alert: "권한이 없습니다." unless current_admin.admin?
  end

  def require_super_admin!
    redirect_to admin_root_path, alert: "권한이 없습니다." unless current_admin.super_admin?
  end
end
