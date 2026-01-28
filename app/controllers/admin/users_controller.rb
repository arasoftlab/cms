class Admin::UsersController < Admin::BaseController
  before_action :set_user, only: [:show, :edit, :update, :destroy, :permissions]

  def index
    @users = User.includes(:roles).ordered.page(params[:page]).per(20)
  end

  def show
  end

  def new
    @user = User.new
    @roles = Role.ordered
  end

  def edit
    @roles = Role.ordered
  end

  def create
    @user = User.new(user_params)

    if @user.save
      update_roles
      redirect_to admin_users_path, notice: "사용자가 생성되었습니다."
    else
      @roles = Role.ordered
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if params[:user][:password].blank?
      params[:user].delete(:password)
      params[:user].delete(:password_confirmation)
    end

    if @user.update(user_params)
      update_roles
      redirect_to admin_users_path, notice: "사용자가 수정되었습니다."
    else
      @roles = Role.ordered
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @user.destroy
    redirect_to admin_users_path, notice: "사용자가 삭제되었습니다."
  end

  def permissions
    @boards = Board.ordered
    @pages = Page.ordered

    if request.patch?
      # 게시판 권한 업데이트
      @user.board_permissions.destroy_all
      if params[:board_permissions].present?
        params[:board_permissions].each do |board_id, perms|
          @user.board_permissions.create(
            board_id: board_id,
            can_view: perms[:can_view] == "1",
            can_write: perms[:can_write] == "1",
            can_edit: perms[:can_edit] == "1",
            can_delete: perms[:can_delete] == "1",
            can_print: perms[:can_print] == "1",
            can_excel_download: perms[:can_excel_download] == "1",
            can_excel_upload: perms[:can_excel_upload] == "1"
          )
        end
      end

      # 인트라넷 권한 업데이트
      intranet_perm = @user.intranet_permission || @user.build_intranet_permission
      intranet_perm.can_access = params[:intranet_access] == "1"
      intranet_perm.save

      redirect_to permissions_admin_user_path(@user), notice: "권한이 저장되었습니다."
    end
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def user_params
    params.require(:user).permit(:email, :password, :password_confirmation, :name, :phone, :department, :position, :active)
  end

  def update_roles
    @user.user_roles.destroy_all
    if params[:role_ids].present?
      params[:role_ids].each do |role_id|
        @user.user_roles.create(role_id: role_id)
      end
    end
  end
end
