class Admin::AdminMenusController < Admin::BaseController
  before_action :set_menu, only: [:edit, :update, :destroy, :move_up, :move_down, :toggle_active]

  def index
    @menus = AdminMenu.nested_tree
  end

  def new
    @menu = AdminMenu.new(parent_id: params[:parent_id])
    @parent_options = parent_options
  end

  def create
    @menu = AdminMenu.new(menu_params)
    
    if @menu.position.blank? || @menu.position.zero?
      max_position = AdminMenu.where(parent_id: @menu.parent_id).maximum(:position) || -1
      @menu.position = max_position + 1
    end

    if @menu.save
      redirect_to admin_menus_path(anchor: 'admin-menu'), notice: "메뉴 '#{@menu.name}'이(가) 생성되었습니다."
    else
      @parent_options = parent_options
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @parent_options = parent_options(exclude: @menu)
  end

  def update
    if @menu.update(menu_params)
      redirect_to admin_menus_path(anchor: 'admin-menu'), notice: "메뉴 '#{@menu.name}'이(가) 수정되었습니다."
    else
      @parent_options = parent_options(exclude: @menu)
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    name = @menu.name
    @menu.destroy
    redirect_to admin_menus_path(anchor: 'admin-menu'), notice: "메뉴 '#{name}'이(가) 삭제되었습니다."
  end

  def move_up
    prev_menu = AdminMenu.where(parent_id: @menu.parent_id)
                         .where('position < ?', @menu.position)
                         .order(position: :desc).first
    
    if prev_menu
      swap_positions(@menu, prev_menu)
    end
    redirect_to admin_menus_path(anchor: 'admin-menu')
  end

  def move_down
    next_menu = AdminMenu.where(parent_id: @menu.parent_id)
                         .where('position > ?', @menu.position)
                         .order(position: :asc).first
    
    if next_menu
      swap_positions(@menu, next_menu)
    end
    redirect_to admin_menus_path(anchor: 'admin-menu')
  end

  def toggle_active
    @menu.update(active: !@menu.active)
    redirect_to admin_menus_path(anchor: 'admin-menu')
  end

  def create_defaults
    AdminMenu.create_default_menus!
    redirect_to admin_menus_path(anchor: 'admin-menu'), notice: "기본 메뉴가 생성되었습니다."
  end

  private

  def set_menu
    @menu = AdminMenu.find(params[:id])
  end

  def menu_params
    params.require(:admin_menu).permit(:name, :path, :icon, :parent_id, :position, :menu_type, :target, :active, :description)
  end

  def parent_options(exclude: nil)
    menus = AdminMenu.where(menu_type: ['link', 'header']).ordered
    menus = menus.where.not(id: exclude.id) if exclude.present?
    
    if exclude.present?
      descendant_ids = collect_descendant_ids(exclude)
      menus = menus.where.not(id: descendant_ids) if descendant_ids.any?
    end
    
    menus.map { |m| [m.display_name_with_depth, m.id] }
  end

  def collect_descendant_ids(menu)
    ids = []
    menu.children.each do |child|
      ids << child.id
      ids += collect_descendant_ids(child)
    end
    ids
  end

  def swap_positions(menu1, menu2)
    AdminMenu.transaction do
      pos1, pos2 = menu1.position, menu2.position
      menu1.update!(position: pos2)
      menu2.update!(position: pos1)
    end
  end
end
