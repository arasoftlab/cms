class Api::PostsController < Api::BaseController
  before_action :set_post
  
  # GET /api/posts/:id
  def show
    board = @post.board
    
    unless board.api_enabled?
      render json: { success: false, error: '이 게시판은 API 접근이 허용되지 않습니다.' }, status: :forbidden
      return
    end
    
    unless can_access_board?(board)
      render json: { success: false, error: '접근 권한이 없습니다.' }, status: :forbidden
      return
    end
    
    # 조회수 증가
    @post.increment!(:view_count)
    
    render json: {
      success: true,
      post: post_detail_json(@post)
    }
  end
  
  private
  
  def set_post
    @post = Post.published_posts.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { success: false, error: '게시글을 찾을 수 없습니다.' }, status: :not_found
  end
  
  def can_access_board?(board)
    return true unless board.require_login?
    current_api_user.can_view_board?(board)
  end
  
  def post_detail_json(post)
    data = {
      id: post.id,
      title: post.title,
      content: post.content,
      category: post.category,
      author_name: post.author_name,
      view_count: post.view_count,
      created_at: post.created_at.iso8601,
      updated_at: post.updated_at.iso8601,
      board: {
        id: post.board.id,
        name: post.board.name,
        identifier: post.board.identifier
      }
    }
    
    # 첨부파일
    if post.attachments.attached?
      data[:attachments] = post.attachments.map do |attachment|
        {
          filename: attachment.filename.to_s,
          content_type: attachment.content_type,
          byte_size: attachment.byte_size,
          url: Rails.application.routes.url_helpers.rails_blob_url(attachment, only_path: true)
        }
      end
    end
    
    data
  end
end
