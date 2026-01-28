class Admin::AdminStylesController < Admin::BaseController
  before_action :set_style, only: [:edit, :update, :destroy, :set_default, :toggle_page]
  
  def index
    @styles = AdminStyle.all.order(is_default: :desc, created_at: :desc)
    @current_style = AdminStyle.current
  end
  
  def new
    @style = AdminStyle.new
  end
  
  def create
    @style = AdminStyle.new(style_params)
    
    if @style.save
      # 페이지 설정 저장
      save_page_settings
      redirect_to admin_admin_styles_path, notice: '스타일이 생성되었습니다.'
    else
      render :new, status: :unprocessable_entity
    end
  end
  
  def edit
  end
  
  def update
    if @style.update(style_params)
      save_page_settings
      redirect_to admin_admin_styles_path, notice: '스타일이 수정되었습니다.'
    else
      render :edit, status: :unprocessable_entity
    end
  end
  
  def destroy
    if @style.is_default?
      redirect_to admin_admin_styles_path, alert: '기본 스타일은 삭제할 수 없습니다.'
    else
      @style.destroy
      redirect_to admin_admin_styles_path, notice: '스타일이 삭제되었습니다.'
    end
  end
  
  def set_default
    @style.set_as_default!
    redirect_to admin_admin_styles_path, notice: "'#{@style.name}'이(가) 기본 스타일로 설정되었습니다."
  end
  
  def toggle_page
    page_type = params[:page_type]
    page = @style.admin_style_pages.find_or_initialize_by(page_type: page_type)
    page.enabled = !page.enabled?
    page.save!
    
    redirect_to edit_admin_admin_style_path(@style), notice: "#{AdminStyle::PAGE_TYPES[page_type]} 페이지 설정이 변경되었습니다."
  end
  
  def create_default
    AdminStyle.create_default!
    redirect_to admin_admin_styles_path, notice: '기본 스타일이 생성되었습니다.'
  end
  
  private
  
  def set_style
    @style = AdminStyle.find(params[:id])
  end
  
  def style_params
    params.require(:admin_style).permit(
      :name, :description, :primary_color, :secondary_color, :accent_color,
      :danger_color, :warning_color, :background_color, :card_background,
      :text_color, :text_muted_color, :border_color, :border_radius,
      :shadow_style, :header_gradient_start, :header_gradient_end, :active
    )
  end
  
  def save_page_settings
    return unless params[:pages].present?
    
    AdminStyle::PAGE_TYPES.keys.each do |page_type|
      page = @style.admin_style_pages.find_or_initialize_by(page_type: page_type)
      page.enabled = params[:pages][page_type] == '1'
      page.save!
    end
  end
end
