class IntranetController < ApplicationController
  layout "intranet"

  def index
    @intranet_pages = IntranetPage.published_pages.ordered
    
    # 외부 게시판 (대시보드 표시용)
    @external_boards_for_dashboard = ExternalBoard.for_dashboard.display_ordered.includes(:external_site, :external_posts)
    
    # 통계 데이터
    @stats = {
      total_users: User.count,
      active_users: User.active.count,
      total_boards: Board.active.count,
      total_posts: Post.published_posts.count,
      today_posts: Post.published_posts.where("created_at >= ?", Date.today).count,
      total_views: Post.sum(:view_count)
    }
    
    # 최근 7일간 게시글 통계
    @posts_by_day = (0..6).map do |i|
      date = i.days.ago.to_date
      {
        date: date.strftime("%m/%d"),
        count: Post.published_posts.where(created_at: date.beginning_of_day..date.end_of_day).count
      }
    end.reverse
    
    # 게시판별 게시글 수
    @posts_by_board = Board.active.for_intranet.map do |board|
      {
        name: board.name,
        count: board.posts.published_posts.count
      }
    end
    
    # 부서별 사용자 수
    @users_by_department = User.active.where.not(department: [nil, ""])
                                .group(:department)
                                .count
                                .sort_by { |_, v| -v }
                                .first(5)
                                .to_h
    
    # 최근 30일간 방문자 (조회수 기준)
    @views_by_week = (0..3).map do |i|
      start_date = (i * 7).days.ago.to_date
      end_date = ((i * 7) - 6).days.ago.to_date
      end_date = Date.today if i == 0
      
      views = Post.where(updated_at: end_date.beginning_of_day..start_date.end_of_day).sum(:view_count)
      {
        week: "#{start_date.strftime('%m/%d')}",
        views: views
      }
    end.reverse
  end

  def show
    @intranet_page = IntranetPage.friendly.find(params[:slug])
    
    unless @intranet_page.published?
      raise ActiveRecord::RecordNotFound unless admin_signed_in?
    end
  rescue ActiveRecord::RecordNotFound
    redirect_to intranet_root_path, alert: "페이지를 찾을 수 없습니다."
  end

  def board_index
    @board = Board.active.for_intranet.find_by!(identifier: params[:board_id])
    @posts = @board.posts.published_posts
    
    # 검색 처리
    @search_keyword = params[:q].to_s.strip
    @search_type = params[:search_type].presence_in(%w[title content author all]) || "all"
    
    if @search_keyword.present?
      case @search_type
      when "title"
        @posts = @posts.where("title LIKE ?", "%#{@search_keyword}%")
      when "content"
        @posts = @posts.where("content LIKE ?", "%#{@search_keyword}%")
      when "author"
        @posts = @posts.where("author_name LIKE ?", "%#{@search_keyword}%")
      else # all
        @posts = @posts.where("title LIKE ? OR content LIKE ? OR author_name LIKE ?", 
                              "%#{@search_keyword}%", "%#{@search_keyword}%", "%#{@search_keyword}%")
      end
    end
    
    # 정렬 처리
    sort_column = params[:sort].presence_in(%w[title author_name created_at view_count]) || "created_at"
    sort_direction = params[:direction].presence_in(%w[asc desc]) || "desc"
    @posts = @posts.reorder("is_notice DESC, #{sort_column} #{sort_direction}")
    
    @posts = @posts.page(params[:page]).per(@board.posts_per_page)
    @notices = @board.posts.published_posts.notices.recent.limit(5)
    @sort_column = sort_column
    @sort_direction = sort_direction
  rescue ActiveRecord::RecordNotFound
    redirect_to intranet_root_path, alert: "게시판을 찾을 수 없습니다."
  end

  def board_show
    @board = Board.active.for_intranet.find_by!(identifier: params[:board_id])
    @post = @board.posts.published_posts.find(params[:id])
    @post.increment_view_count!
  rescue ActiveRecord::RecordNotFound
    redirect_to intranet_root_path, alert: "게시글을 찾을 수 없습니다."
  end

  def board_new
    @board = Board.active.for_intranet.find_by!(identifier: params[:board_id])
    unless @board.allow_user_post?
      redirect_to intranet_board_posts_path(@board), alert: "글쓰기가 허용되지 않은 게시판입니다."
      return
    end
    @post = @board.posts.new
  rescue ActiveRecord::RecordNotFound
    redirect_to intranet_root_path, alert: "게시판을 찾을 수 없습니다."
  end

  def board_create
    @board = Board.active.for_intranet.find_by!(identifier: params[:board_id])
    unless @board.allow_user_post?
      redirect_to intranet_board_posts_path(@board), alert: "글쓰기가 허용되지 않은 게시판입니다."
      return
    end

    @post = @board.posts.new(board_post_params)
    @post.status = :published
    @post.published_at = Time.current

    if @post.save
      redirect_to intranet_board_post_path(@board, @post), notice: "게시글이 등록되었습니다."
    else
      render :board_new, status: :unprocessable_entity
    end
  rescue ActiveRecord::RecordNotFound
    redirect_to intranet_root_path, alert: "게시판을 찾을 수 없습니다."
  end

  def board_export
    @board = Board.active.for_intranet.find_by!(identifier: params[:board_id])
    unless @board.allow_excel_download?
      redirect_to intranet_board_posts_path(@board), alert: "엑셀 다운로드가 허용되지 않은 게시판입니다."
      return
    end

    @posts = @board.posts.published_posts.order(created_at: :desc)
    
    respond_to do |format|
      format.xlsx {
        response.headers['Content-Disposition'] = "attachment; filename=\"#{@board.name}_#{Date.today}.xlsx\""
        render template: "boards/export"
      }
    end
  rescue ActiveRecord::RecordNotFound
    redirect_to intranet_root_path, alert: "게시판을 찾을 수 없습니다."
  end

  def board_import
    @board = Board.active.for_intranet.find_by!(identifier: params[:board_id])
    unless @board.allow_excel_upload?
      redirect_to intranet_board_posts_path(@board), alert: "엑셀 업로드가 허용되지 않은 게시판입니다."
      return
    end

    if params[:file].blank?
      redirect_to intranet_board_posts_path(@board), alert: "파일을 선택해주세요."
      return
    end

    file = params[:file]
    
    unless file.content_type.in?(['application/vnd.openxmlformats-officedocument.spreadsheetml.sheet', 'application/vnd.ms-excel'])
      redirect_to intranet_board_posts_path(@board), alert: "엑셀 파일(.xlsx, .xls)만 업로드 가능합니다."
      return
    end

    begin
      spreadsheet = Roo::Spreadsheet.open(file.path)
      header = spreadsheet.row(1)
      
      success_count = 0
      error_count = 0
      
      (2..spreadsheet.last_row).each do |i|
        row = Hash[[header, spreadsheet.row(i)].transpose]
        
        post = @board.posts.new(
          title: row["제목"],
          content: row["내용"],
          author_name: row["작성자"] || "익명",
          author_email: row["이메일"],
          category: row["카테고리"],
          status: :published,
          published_at: Time.current
        )
        
        if post.save
          success_count += 1
        else
          error_count += 1
        end
      end
      
      redirect_to intranet_board_posts_path(@board), notice: "#{success_count}개 게시글 업로드 완료#{error_count > 0 ? ", #{error_count}개 실패" : ""}"
    rescue => e
      redirect_to intranet_board_posts_path(@board), alert: "파일 처리 중 오류가 발생했습니다."
    end
  rescue ActiveRecord::RecordNotFound
    redirect_to intranet_root_path, alert: "게시판을 찾을 수 없습니다."
  end

  def board_template
    @board = Board.active.for_intranet.find_by!(identifier: params[:board_id])
    unless @board.allow_excel_upload?
      redirect_to intranet_board_posts_path(@board), alert: "엑셀 업로드가 허용되지 않은 게시판입니다."
      return
    end

    respond_to do |format|
      format.xlsx {
        response.headers['Content-Disposition'] = "attachment; filename=\"게시글_업로드_템플릿.xlsx\""
        render template: "boards/template"
      }
    end
  rescue ActiveRecord::RecordNotFound
    redirect_to intranet_root_path, alert: "게시판을 찾을 수 없습니다."
  end

  # 외부 게시판 목록
  def external_board
    @external_board = ExternalBoard.display_enabled.find(params[:id])
    @external_site = @external_board.external_site
    
    # 동기화 필요시 자동 동기화
    if @external_board.needs_sync?
      @external_board.sync_all_posts
      @external_board.reload
    end
    
    @posts = @external_board.external_posts
    
    # 검색 처리
    @search_keyword = params[:q].to_s.strip
    @search_type = params[:search_type].presence_in(%w[title author all]) || "all"
    
    if @search_keyword.present?
      case @search_type
      when "title"
        @posts = @posts.where("title LIKE ?", "%#{@search_keyword}%")
      when "author"
        @posts = @posts.where("author_name LIKE ?", "%#{@search_keyword}%")
      else # all
        @posts = @posts.where("title LIKE ? OR author_name LIKE ?", 
                              "%#{@search_keyword}%", "%#{@search_keyword}%")
      end
    end
    
    # 페이지당 게시물 수
    @per_page = params[:per_page].to_i
    @per_page = 20 unless [10, 20, 50, 100].include?(@per_page)
    
    @posts = @posts.ordered.page(params[:page]).per(@per_page)
  rescue ActiveRecord::RecordNotFound
    redirect_to intranet_root_path, alert: "게시판을 찾을 수 없습니다."
  end

  # 외부 게시글 상세 (프록시)
  def external_post
    @external_board = ExternalBoard.display_enabled.find(params[:id])
    @external_post = @external_board.external_posts.find_by!(remote_id: params[:post_id])
    @external_site = @external_board.external_site
    
    # 컨텐츠가 없거나 오래된 경우 스크래핑
    if @external_post.needs_content_fetch?
      if @external_site.data_fetch_type == 'scraping'
        result = @external_post.fetch_content_by_scraping
        @fetch_error = result[:error] unless result[:success]
      else
        # API 방식
        @external_post.refresh!
      end
      @external_post.reload
    end
  rescue ActiveRecord::RecordNotFound
    redirect_to intranet_root_path, alert: "게시글을 찾을 수 없습니다."
  end

  # Proxmox 상태 보기
  def proxmox
    @proxmox_servers = ProxmoxServer.active.ordered
    @dashboard_data = {}
    
    @proxmox_servers.each do |server|
      @dashboard_data[server.id] = server.fetch_dashboard_data
    end
  end

  # UPS 상태 보기
  def ups
    @ups_devices = UpsDevice.active.ordered
    @dashboard_data = {}
    
    @ups_devices.each do |device|
      @dashboard_data[device.id] = device.fetch_dashboard_data
    end
  end

  # SNMP 장비 모니터링
  def snmp
    @snmp_devices = SnmpDevice.active.ordered
    @device_type = params[:type]
    @snmp_devices = @snmp_devices.by_type(@device_type) if @device_type.present?
    
    @dashboard_data = {}
    @snmp_devices.each do |device|
      @dashboard_data[device.id] = {
        system: device.fetch_system_info,
        interfaces: device.fetch_interfaces,
        storage: device.fetch_storage,
        processors: device.fetch_processors
      }
    end
  end

  private

  def board_post_params
    @board ||= Board.find_by!(identifier: params[:board_id])
    permitted = [:title, :content, :author_name, :author_email, :category, :password]
    permitted << { attachments: [] } if @board.allow_attachments?
    params.require(:post).permit(permitted)
  end
end
