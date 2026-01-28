class Admin::IntranetMenusController < Admin::BaseController
    before_action :set_menu, only: [:edit, :update, :destroy, :move_up, :move_down, :toggle_active]

    def index
      @menus = IntranetMenu.nested_tree
      @root_menus = IntranetMenu.root_menus.ordered
    end

    def new
      @menu = IntranetMenu.new(parent_id: params[:parent_id])
      @parent_options = parent_options
    end

    def create
      @menu = IntranetMenu.new(menu_params)
      
      # 순서 자동 설정
      if @menu.position.blank? || @menu.position.zero?
        max_position = IntranetMenu.where(parent_id: @menu.parent_id).maximum(:position) || -1
        @menu.position = max_position + 1
      end

      if @menu.save
        redirect_to admin_intranet_menus_path, notice: "메뉴 '#{@menu.name}'이(가) 생성되었습니다."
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
        redirect_to admin_intranet_menus_path, notice: "메뉴 '#{@menu.name}'이(가) 수정되었습니다."
      else
        @parent_options = parent_options(exclude: @menu)
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      name = @menu.name
      @menu.destroy_with_children
      redirect_to admin_intranet_menus_path, notice: "메뉴 '#{name}'이(가) 삭제되었습니다."
    end

    def move_up
      prev_menu = IntranetMenu.where(parent_id: @menu.parent_id)
                              .where('position < ?', @menu.position)
                              .order(position: :desc).first
      
      if prev_menu
        swap_positions(@menu, prev_menu)
        redirect_to admin_intranet_menus_path, notice: "메뉴 순서가 변경되었습니다."
      else
        redirect_to admin_intranet_menus_path, alert: "더 이상 위로 이동할 수 없습니다."
      end
    end

    def move_down
      next_menu = IntranetMenu.where(parent_id: @menu.parent_id)
                              .where('position > ?', @menu.position)
                              .order(position: :asc).first
      
      if next_menu
        swap_positions(@menu, next_menu)
        redirect_to admin_intranet_menus_path, notice: "메뉴 순서가 변경되었습니다."
      else
        redirect_to admin_intranet_menus_path, alert: "더 이상 아래로 이동할 수 없습니다."
      end
    end

    def toggle_active
      @menu.update(active: !@menu.active)
      status = @menu.active? ? '활성화' : '비활성화'
      redirect_to admin_intranet_menus_path, notice: "메뉴 '#{@menu.name}'이(가) #{status}되었습니다."
    end

    def reorder
      params[:menu_ids].each_with_index do |id, index|
        IntranetMenu.where(id: id).update_all(position: index)
      end
      head :ok
    end

    def create_defaults
      IntranetMenu.create_default_menus!
      redirect_to admin_intranet_menus_path, notice: "기본 메뉴가 생성되었습니다."
    end

    private

    def set_menu
      @menu = IntranetMenu.find(params[:id])
    end

    def menu_params
      params.require(:intranet_menu).permit(
        :name, :path, :icon, :parent_id, :position, 
        :menu_type, :target, :active, :description, :external_board_id
      )
    end

    def parent_options(exclude: nil)
      menus = IntranetMenu.where(menu_type: ['link', 'header']).ordered
      menus = menus.where.not(id: exclude.id) if exclude.present?
      
      # 자기 자신의 자식은 부모로 설정할 수 없음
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
      IntranetMenu.transaction do
        pos1, pos2 = menu1.position, menu2.position
        menu1.update!(position: pos2)
        menu2.update!(position: pos1)
      end
    end
end
