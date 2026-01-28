class ExternalBoardsController < ApplicationController
  before_action :set_external_board
  before_action :sync_if_needed, only: [:index, :show]
  
  def index
    @posts = @external_board.external_posts.ordered.page(params[:page]).per(20)
  end
  
  def show
    @post = @external_board.external_posts.find_by!(remote_id: params[:id])
    
    # 원본 서버에서 최신 데이터 가져오기 (선택적)
    if params[:refresh] == 'true'
      @post.refresh!
    end
  end
  
  private
  
  def set_external_board
    @external_site = ExternalSite.active.find(params[:site_id])
    @external_board = @external_site.external_boards.active.find_by!(identifier: params[:board_id])
  end
  
  def sync_if_needed
    if @external_board.sync_enabled? && @external_board.needs_sync?
      @external_board.sync_posts(page: 1, per_page: 50)
    end
  end
end
