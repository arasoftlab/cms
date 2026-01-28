class Admin::MenuItemsController < Admin::BaseController
  before_action :set_menu
  before_action :set_menu_item, only: [:edit, :update, :destroy, :move_up, :move_down]
  before_action :set_form_data, only: [:new, :edit, :create, :update]

  def new
    @menu_item = @menu.menu_items.new
  end

  def edit
    @parent_items = @parent_items.where.not(id: @menu_item.id)
  end

  def create
    @menu_item = @menu.menu_items.new(menu_item_params)
    
    # 순서 자동 설정
    if @menu_item.position.blank?
      max_position = @menu.menu_items.where(parent_id: @menu_item.parent_id).maximum(:position) || -1
      @menu_item.position = max_position + 1
    end

    if @menu_item.save
      redirect_to admin_menus_path, notice: "메뉴 항목이 생성되었습니다."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @menu_item.update(menu_item_params)
      redirect_to admin_menus_path, notice: "메뉴 항목이 수정되었습니다."
    else
      @parent_items = @parent_items.where.not(id: @menu_item.id)
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @menu_item.destroy
    redirect_to admin_menus_path, notice: "메뉴 항목이 삭제되었습니다."
  end

  def move_up
    prev_item = @menu.menu_items.where(parent_id: @menu_item.parent_id)
                                .where('position < ?', @menu_item.position)
                                .order(position: :desc).first
    
    if prev_item
      swap_positions(@menu_item, prev_item)
      redirect_to admin_menus_path, notice: "메뉴 순서가 변경되었습니다."
    else
      redirect_to admin_menus_path, alert: "더 이상 위로 이동할 수 없습니다."
    end
  end

  def move_down
    next_item = @menu.menu_items.where(parent_id: @menu_item.parent_id)
                                .where('position > ?', @menu_item.position)
                                .order(position: :asc).first
    
    if next_item
      swap_positions(@menu_item, next_item)
      redirect_to admin_menus_path, notice: "메뉴 순서가 변경되었습니다."
    else
      redirect_to admin_menus_path, alert: "더 이상 아래로 이동할 수 없습니다."
    end
  end

  private

  def set_menu
    @menu = Menu.find(params[:menu_id])
  end

  def set_menu_item
    @menu_item = @menu.menu_items.find(params[:id])
  end

  def set_form_data
    @pages = Page.ordered
    @boards = Board.active.ordered
    @parent_items = @menu.menu_items.root_items
  end

  def menu_item_params
    params.require(:menu_item).permit(:title, :url, :target, :position, :parent_id, :page_id, :board_id)
  end

  def swap_positions(item1, item2)
    MenuItem.transaction do
      pos1, pos2 = item1.position, item2.position
      item1.update!(position: pos2)
      item2.update!(position: pos1)
    end
  end
end
