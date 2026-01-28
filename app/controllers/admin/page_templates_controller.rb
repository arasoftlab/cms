class Admin::PageTemplatesController < Admin::BaseController
  before_action :set_page_template, only: [:show, :edit, :update, :destroy]

  def index
    @page_templates = PageTemplate.ordered.page(params[:page]).per(20)
  end

  def show
  end

  def new
    @page_template = PageTemplate.new
  end

  def edit
  end

  def create
    @page_template = PageTemplate.new(page_template_params)

    if @page_template.save
      redirect_to admin_page_templates_path, notice: "템플릿이 생성되었습니다."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @page_template.update(page_template_params)
      redirect_to admin_page_templates_path, notice: "템플릿이 수정되었습니다."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @page_template.destroy
    redirect_to admin_page_templates_path, notice: "템플릿이 삭제되었습니다."
  end

  private

  def set_page_template
    @page_template = PageTemplate.find(params[:id])
  end

  def page_template_params
    params.require(:page_template).permit(:name, :identifier, :description, :html_structure, :css_classes, :thumbnail, :active, :position)
  end
end
