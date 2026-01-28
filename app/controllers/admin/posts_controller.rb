class Admin::PostsController < Admin::BaseController
  before_action :set_board
  before_action :set_post, only: [:show, :edit, :update, :destroy]

  def index
    @posts = @board.posts
    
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
    @posts = @posts.order("#{sort_column} #{sort_direction}")
    
    @posts = @posts.page(params[:page]).per(20)
    @sort_column = sort_column
    @sort_direction = sort_direction
  end

  def export
    @posts = @board.posts.order(created_at: :desc)
    
    package = ::Axlsx::Package.new
    wb = package.workbook
    
    wb.add_worksheet(name: @board.name) do |sheet|
      header_style = sheet.styles.add_style(
        bg_color: "4472C4",
        fg_color: "FFFFFF",
        b: true,
        alignment: { horizontal: :center, vertical: :center },
        border: { style: :thin, color: "000000" }
      )
      
      cell_style = sheet.styles.add_style(
        alignment: { vertical: :center, wrap_text: true },
        border: { style: :thin, color: "CCCCCC" }
      )
      
      date_style = sheet.styles.add_style(
        alignment: { horizontal: :center, vertical: :center },
        border: { style: :thin, color: "CCCCCC" },
        format_code: "yyyy-mm-dd hh:mm"
      )
      
      number_style = sheet.styles.add_style(
        alignment: { horizontal: :center, vertical: :center },
        border: { style: :thin, color: "CCCCCC" }
      )

      sheet.add_row ["번호", "제목", "작성자", "이메일", "카테고리", "공지여부", "상태", "조회수", "작성일"], style: header_style

      @posts.each_with_index do |post, index|
        sheet.add_row [
          index + 1,
          post.title,
          post.author_name,
          post.author_email,
          post.category,
          post.is_notice? ? "Y" : "N",
          post.status == "published" ? "게시됨" : "초안",
          post.view_count,
          post.created_at&.strftime("%Y-%m-%d %H:%M")
        ], style: [number_style, cell_style, cell_style, cell_style, cell_style, number_style, cell_style, number_style, cell_style]
      end

      sheet.column_widths 8, 50, 15, 25, 15, 10, 10, 10, 20
    end
    
    send_data package.to_stream.read,
              filename: "#{@board.name}_게시글_#{Date.today}.xlsx",
              type: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
  end

  def import
    if params[:file].blank?
      redirect_to admin_board_posts_path(@board), alert: "파일을 선택해주세요."
      return
    end

    file = params[:file]
    
    unless file.content_type.in?(['application/vnd.openxmlformats-officedocument.spreadsheetml.sheet', 'application/vnd.ms-excel'])
      redirect_to admin_board_posts_path(@board), alert: "엑셀 파일(.xlsx, .xls)만 업로드 가능합니다."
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
          author_name: row["작성자"] || "관리자",
          author_email: row["이메일"],
          category: row["카테고리"],
          is_notice: row["공지여부"]&.downcase == "y" || row["공지여부"] == "예",
          status: :published,
          published_at: Time.current
        )
        
        if post.save
          success_count += 1
        else
          error_count += 1
        end
      end
      
      redirect_to admin_board_posts_path(@board), notice: "#{success_count}개 게시글 업로드 완료. #{error_count > 0 ? "#{error_count}개 실패." : ""}"
    rescue => e
      redirect_to admin_board_posts_path(@board), alert: "파일 처리 중 오류가 발생했습니다: #{e.message}"
    end
  end

  def download_template
    package = ::Axlsx::Package.new
    wb = package.workbook
    
    wb.add_worksheet(name: "게시글 업로드") do |sheet|
      header_style = sheet.styles.add_style(
        bg_color: "4472C4",
        fg_color: "FFFFFF",
        b: true,
        alignment: { horizontal: :center, vertical: :center },
        border: { style: :thin, color: "000000" }
      )
      
      desc_style = sheet.styles.add_style(
        fg_color: "666666",
        i: true,
        alignment: { vertical: :center, wrap_text: true },
        border: { style: :thin, color: "CCCCCC" }
      )

      sheet.add_row ["제목", "내용", "작성자", "이메일", "카테고리", "공지여부"], style: header_style
      
      sheet.add_row [
        "필수: 게시글 제목",
        "필수: 게시글 내용 (HTML 가능)",
        "선택: 작성자명 (기본: 관리자)",
        "선택: 작성자 이메일",
        "선택: 카테고리",
        "선택: Y 또는 N"
      ], style: desc_style
      
      sheet.add_row ["샘플 게시글 제목", "게시글 내용입니다.", "홍길동", "hong@example.com", "일반", "N"]

      sheet.column_widths 30, 50, 15, 25, 15, 12
    end
    
    send_data package.to_stream.read,
              filename: "게시글_업로드_템플릿.xlsx",
              type: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
  end

  def show
  end

  def new
    @post = @board.posts.new
  end

  def edit
  end

  def create
    @post = @board.posts.new(post_params)

    if @post.save
      redirect_to admin_board_posts_path(@board), notice: "게시글이 생성되었습니다."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @post.update(post_params)
      redirect_to admin_board_posts_path(@board), notice: "게시글이 수정되었습니다."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @post.destroy
    redirect_to admin_board_posts_path(@board), notice: "게시글이 삭제되었습니다."
  end

  private

  def set_board
    @board = Board.find_by!(identifier: params[:board_id])
  end

  def set_post
    @post = @board.posts.find(params[:id])
  end

  def post_params
    params.require(:post).permit(:title, :content, :author_name, :author_email, :category, :is_notice, :is_secret, :status, :published_at, attachments: [])
  end
end
