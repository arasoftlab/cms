class Api::BoardsController < Api::BaseController
  before_action :set_board, only: [:show, :posts]
  
  # GET /api/boards
  def index
    boards = Board.active.where(api_enabled: true).ordered
    
    # 사용자 권한에 따라 필터링
    if params[:accessible_only] == 'true'
      boards = boards.select { |b| can_access_board?(b) }
    end
    
    render json: {
      success: true,
      boards: boards.map { |b| board_json(b) }
    }
  end
  
  # GET /api/boards/:identifier
  def show
    unless @board.api_enabled?
      render json: { success: false, error: '이 게시판은 API 접근이 허용되지 않습니다.' }, status: :forbidden
      return
    end
    
    unless can_access_board?(@board)
      render json: { success: false, error: '접근 권한이 없습니다.' }, status: :forbidden
      return
    end
    
    render json: {
      success: true,
      board: board_json(@board, include_details: true)
    }
  end
  
  # GET /api/boards/:identifier/posts
  def posts
    unless @board.api_enabled?
      render json: { success: false, error: '이 게시판은 API 접근이 허용되지 않습니다.' }, status: :forbidden
      return
    end
    
    unless can_access_board?(@board)
      render json: { success: false, error: '접근 권한이 없습니다.' }, status: :forbidden
      return
    end
    
    posts = @board.posts.published_posts.recent
    
    # 검색
    if params[:search].present?
      posts = posts.where("title LIKE ? OR content LIKE ?", "%#{params[:search]}%", "%#{params[:search]}%")
    end
    
    # 카테고리 필터
    if params[:category].present?
      posts = posts.where(category: params[:category])
    end
    
    # 페이징
    page = (params[:page] || 1).to_i
    per_page = (params[:per_page] || 20).to_i.clamp(1, 100)
    total_count = posts.count
    posts = posts.offset((page - 1) * per_page).limit(per_page)
    
    render json: {
      success: true,
      board: { id: @board.id, name: @board.name, identifier: @board.identifier },
      posts: posts.map { |p| post_json(p) },
      pagination: {
        current_page: page,
        per_page: per_page,
        total_count: total_count,
        total_pages: (total_count.to_f / per_page).ceil
      }
    }
  end
  
  private
  
  def set_board
    @board = Board.find_by!(identifier: params[:identifier])
  rescue ActiveRecord::RecordNotFound
    render json: { success: false, error: '게시판을 찾을 수 없습니다.' }, status: :not_found
  end
  
  def can_access_board?(board)
    return true unless board.require_login?
    current_api_user.can_view_board?(board)
  end
  
  def board_json(board, include_details: false)
    data = {
      id: board.id,
      name: board.name,
      identifier: board.identifier,
      description: board.description,
      board_type: board.board_type,
      post_count: board.posts.published_posts.count
    }
    
    if include_details
      data[:use_category] = board.use_category
      data[:allow_comments] = board.allow_comments
      data[:categories] = board.posts.where.not(category: [nil, '']).distinct.pluck(:category)
    end
    
    data
  end
  
  def post_json(post)
    {
      id: post.id,
      title: post.title,
      content: post.content,
      category: post.category,
      author_name: post.author_name,
      view_count: post.view_count,
      created_at: post.created_at.iso8601,
      updated_at: post.updated_at.iso8601
    }
  end
end
