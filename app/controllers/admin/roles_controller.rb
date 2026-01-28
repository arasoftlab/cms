class Admin::RolesController < Admin::BaseController
  before_action :set_role, only: [:edit, :update, :destroy]

  def index
    @roles = Role.ordered
  end

  def new
    @role = Role.new
  end

  def edit
  end

  def create
    @role = Role.new(role_params)

    if @role.save
      redirect_to admin_roles_path, notice: "역할이 생성되었습니다."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @role.update(role_params)
      redirect_to admin_roles_path, notice: "역할이 수정되었습니다."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @role.users.any?
      redirect_to admin_roles_path, alert: "이 역할을 가진 사용자가 있어 삭제할 수 없습니다."
    else
      @role.destroy
      redirect_to admin_roles_path, notice: "역할이 삭제되었습니다."
    end
  end

  private

  def set_role
    @role = Role.find(params[:id])
  end

  def role_params
    params.require(:role).permit(:name, :description)
  end
end
