class Admin::ExternalBoardsController < Admin::BaseController
  before_action :set_external_site
  before_action :set_external_board, only: [:show, :edit, :update, :destroy, :sync]
  
  def index
    @external_boards = @external_site.external_boards.ordered
  end
  
  def show
    @external_posts = @external_board.external_posts.ordered.page(params[:page]).per(20)
  end
  
  def edit
  end
  
  def update
    if @external_board.update(external_board_params)
      redirect_to admin_external_site_external_board_path(@external_site, @external_board), notice: "게시판 설정이 저장되었습니다."
    else
      render :edit, status: :unprocessable_entity
    end
  end
  
  def destroy
    @external_board.destroy
    redirect_to admin_external_site_path(@external_site), notice: "게시판이 삭제되었습니다."
  end
  
  # 게시글 동기화
  def sync
    result = @external_board.sync_all_posts
    
    if result[:success]
      redirect_to admin_external_site_external_board_path(@external_site, @external_board), 
                  notice: "#{result[:total_synced]}개의 게시글을 동기화했습니다."
    else
      redirect_to admin_external_site_external_board_path(@external_site, @external_board), 
                  alert: "동기화 실패: #{result[:error]}"
    end
  end
  
  private
  
  def set_external_site
    @external_site = ExternalSite.find(params[:external_site_id])
  end
  
  def set_external_board
    @external_board = @external_site.external_boards.find(params[:id])
  end
  
  def external_board_params
    params.require(:external_board).permit(
      :active, :sync_enabled, :sync_interval,
      :display_enabled, :display_order, :display_location, 
      :max_posts, :custom_title, :show_on_dashboard
    )
  end
end
