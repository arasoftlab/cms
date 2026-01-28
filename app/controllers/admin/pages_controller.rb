class Admin::PagesController < Admin::BaseController
  before_action :set_page, only: [:show, :edit, :update, :destroy]

  def index
    @pages = Page.ordered.page(params[:page]).per(20)
    @intranet_pages = IntranetPage.order(position: :asc, created_at: :desc).page(params[:intranet_page]).per(20)
  end

  def show
  end

  def new
    @page = Page.new
  end

  def edit
  end

  def create
    @page = Page.new(page_params)

    if @page.save
      redirect_to admin_pages_path, notice: "페이지가 생성되었습니다."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @page.update(page_params)
      redirect_to admin_pages_path, notice: "페이지가 수정되었습니다."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @page.destroy
    redirect_to admin_pages_path, notice: "페이지가 삭제되었습니다."
  end

  private

  def set_page
    @page = Page.friendly.find(params[:id])
  end

  def page_params
    params.require(:page).permit(:title, :slug, :content, :meta_title, :meta_description, :status, :position, :published_at, :featured_image, :page_template_id)
  end
end
