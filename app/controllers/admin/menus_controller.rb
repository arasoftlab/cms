class Admin::MenusController < Admin::BaseController
  before_action :set_menu, only: [:show, :edit, :update, :destroy]

  def index
    @menus = Menu.order(:name).page(params[:page]).per(20)
  end

  def show
    @menu_items = @menu.menu_items.root_items.includes(:children, :page)
  end

  def new
    @menu = Menu.new
  end

  def edit
  end

  def create
    @menu = Menu.new(menu_params)

    if @menu.save
      redirect_to admin_menus_path, notice: "메뉴가 생성되었습니다."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @menu.update(menu_params)
      redirect_to admin_menus_path, notice: "메뉴가 수정되었습니다."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @menu.destroy
    redirect_to admin_menus_path, notice: "메뉴가 삭제되었습니다."
  end

  private

  def set_menu
    @menu = Menu.find(params[:id])
  end

  def menu_params
    params.require(:menu).permit(:name, :identifier)
  end
end
