class BoardsController < ApplicationController
  before_action :set_board
  before_action :set_post, only: [:show, :edit, :update, :destroy, :print, :verify_password]

  def index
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
    @content_blocks = ContentBlock.all.index_by(&:identifier)
    @main_menu = Menu.find_by_identifier("main_menu")
    @sort_column = sort_column
    @sort_direction = sort_direction
  end

  def show
    @post.increment_view_count!
    @content_blocks = ContentBlock.all.index_by(&:identifier)
    @main_menu = Menu.find_by_identifier("main_menu")
  end

  def new
    unless @board.allow_user_post?
      redirect_to board_posts_path(@board), alert: "글쓰기가 허용되지 않은 게시판입니다."
      return
    end
    @post = @board.posts.new
    @content_blocks = ContentBlock.all.index_by(&:identifier)
    @main_menu = Menu.find_by_identifier("main_menu")
  end

  def create
    unless @board.allow_user_post?
      redirect_to board_posts_path(@board), alert: "글쓰기가 허용되지 않은 게시판입니다."
      return
    end

    @post = @board.posts.new(post_params)
    @post.status = :published
    @post.published_at = Time.current

    if @post.save
      redirect_to board_post_path(@board, @post), notice: "게시글이 등록되었습니다."
    else
      @content_blocks = ContentBlock.all.index_by(&:identifier)
      @main_menu = Menu.find_by_identifier("main_menu")
      render :new, status: :unprocessable_entity
    end
  end

  def export
    unless @board.allow_excel_download?
      redirect_to board_posts_path(@board), alert: "엑셀 다운로드가 허용되지 않은 게시판입니다."
      return
    end

    @posts = @board.posts.published_posts.order(created_at: :desc)
    
    respond_to do |format|
      format.xlsx {
        response.headers['Content-Disposition'] = "attachment; filename=\"#{@board.name}_#{Date.today}.xlsx\""
        render template: "boards/export"
      }
    end
  end

  def import
    unless @board.allow_excel_upload?
      redirect_to board_posts_path(@board), alert: "엑셀 업로드가 허용되지 않은 게시판입니다."
      return
    end

    if params[:file].blank?
      redirect_to board_posts_path(@board), alert: "파일을 선택해주세요."
      return
    end

    file = params[:file]
    
    unless file.content_type.in?(['application/vnd.openxmlformats-officedocument.spreadsheetml.sheet', 'application/vnd.ms-excel'])
      redirect_to board_posts_path(@board), alert: "엑셀 파일(.xlsx, .xls)만 업로드 가능합니다."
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
      
      redirect_to board_posts_path(@board), notice: "#{success_count}개 게시글 업로드 완료#{error_count > 0 ? ", #{error_count}개 실패" : ""}"
    rescue => e
      redirect_to board_posts_path(@board), alert: "파일 처리 중 오류가 발생했습니다."
    end
  end

  def download_template
    unless @board.allow_excel_upload?
      redirect_to board_posts_path(@board), alert: "엑셀 업로드가 허용되지 않은 게시판입니다."
      return
    end

    respond_to do |format|
      format.xlsx {
        response.headers['Content-Disposition'] = "attachment; filename=\"게시글_업로드_템플릿.xlsx\""
        render template: "boards/template"
      }
    end
  end

  def edit
    unless @board.allow_edit?
      redirect_to board_post_path(@board, @post), alert: "수정이 허용되지 않은 게시판입니다."
      return
    end

    unless session["post_#{@post.id}_verified"]
      redirect_to board_post_path(@board, @post), alert: "비밀번호 확인이 필요합니다."
      return
    end

    @content_blocks = ContentBlock.all.index_by(&:identifier)
    @main_menu = Menu.find_by_identifier("main_menu")
  end

  def update
    unless @board.allow_edit?
      redirect_to board_post_path(@board, @post), alert: "수정이 허용되지 않은 게시판입니다."
      return
    end

    unless session["post_#{@post.id}_verified"]
      redirect_to board_post_path(@board, @post), alert: "비밀번호 확인이 필요합니다."
      return
    end

    if @post.update(post_params_for_update)
      session.delete("post_#{@post.id}_verified")
      redirect_to board_post_path(@board, @post), notice: "게시글이 수정되었습니다."
    else
      @content_blocks = ContentBlock.all.index_by(&:identifier)
      @main_menu = Menu.find_by_identifier("main_menu")
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    unless @board.allow_delete?
      redirect_to board_post_path(@board, @post), alert: "삭제가 허용되지 않은 게시판입니다."
      return
    end

    unless session["post_#{@post.id}_verified"]
      redirect_to board_post_path(@board, @post), alert: "비밀번호 확인이 필요합니다."
      return
    end

    @post.destroy
    session.delete("post_#{@post.id}_verified")
    redirect_to board_posts_path(@board), notice: "게시글이 삭제되었습니다."
  end

  def print
    unless @board.allow_print?
      redirect_to board_post_path(@board, @post), alert: "인쇄가 허용되지 않은 게시판입니다."
      return
    end

    @content_blocks = ContentBlock.all.index_by(&:identifier)
    render layout: "print"
  end

  def verify_password
    password = params[:password]
    action_type = params[:action_type] # edit, delete

    if @post.verify_password(password)
      session["post_#{@post.id}_verified"] = true
      
      case action_type
      when "edit"
        redirect_to edit_board_post_path(@board, @post)
      when "delete"
        @post.destroy
        redirect_to board_posts_path(@board), notice: "게시글이 삭제되었습니다."
      else
        redirect_to board_post_path(@board, @post)
      end
    else
      redirect_to board_post_path(@board, @post), alert: "비밀번호가 일치하지 않습니다."
    end
  end

  private

  def set_board
    @board = Board.active.for_main_site.find_by!(identifier: params[:board_id])
  end

  def set_post
    @post = @board.posts.published_posts.find(params[:id])
  end

  def post_params
    permitted = [:title, :content, :author_name, :author_email, :category, :password]
    permitted << { attachments: [] } if @board.allow_attachments?
    params.require(:post).permit(permitted)
  end

  def post_params_for_update
    permitted = [:title, :content, :author_name, :author_email, :category]
    permitted << { attachments: [] } if @board.allow_attachments?
    params.require(:post).permit(permitted)
  end
end
