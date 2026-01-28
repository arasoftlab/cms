class Admin::IntranetPagesController < Admin::BaseController
  before_action :set_intranet_page, only: [:show, :edit, :update, :destroy, :delete_attachment]

  def index
    @intranet_pages = IntranetPage.ordered.page(params[:page]).per(20)
  end

  def show
  end

  def new
    @intranet_page = IntranetPage.new
  end

  def edit
  end

  def create
    @intranet_page = IntranetPage.new(intranet_page_params)

    if @intranet_page.save
      redirect_to admin_intranet_pages_path, notice: "인트라넷 페이지가 생성되었습니다."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @intranet_page.update(intranet_page_params)
      redirect_to admin_intranet_pages_path, notice: "인트라넷 페이지가 수정되었습니다."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @intranet_page.destroy
    redirect_to admin_intranet_pages_path, notice: "인트라넷 페이지가 삭제되었습니다."
  end

  def delete_attachment
    attachment = @intranet_page.attachments.find(params[:attachment_id])
    attachment.purge
    redirect_to edit_admin_intranet_page_path(@intranet_page), notice: "첨부파일이 삭제되었습니다."
  end

  private

  def set_intranet_page
    @intranet_page = IntranetPage.friendly.find(params[:id])
  end

  def intranet_page_params
    params.require(:intranet_page).permit(:title, :slug, :content, :status, :published_at, :position, :meta_title, :meta_description, :icon, :show_in_sidebar, attachments: [])
  end
end
