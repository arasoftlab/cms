class Admin::BoardsController < Admin::BaseController
  before_action :set_board, only: [:show, :edit, :update, :destroy, :toggle_active]

  def index
    @boards = Board.ordered.page(params[:page]).per(20)
  end

  def show
    @posts = @board.posts.ordered.page(params[:page]).per(20)
  end

  def new
    @board = Board.new
  end

  def edit
  end

  def create
    @board = Board.new(board_params)

    if @board.save
      redirect_to admin_boards_path, notice: "게시판이 생성되었습니다."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @board.update(board_params)
      redirect_to admin_boards_path, notice: "게시판이 수정되었습니다."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @board.destroy
    redirect_to admin_boards_path, notice: "게시판이 삭제되었습니다."
  end

  def toggle_active
    @board.update(active: !@board.active?)
    status = @board.active? ? "활성화" : "비활성화"
    redirect_to admin_boards_path, notice: "게시판이 #{status}되었습니다."
  end

  private

  def set_board
    @board = Board.find_by!(identifier: params[:id])
  end

  def board_params
    params.require(:board).permit(:name, :identifier, :description, :board_type, :posts_per_page, :allow_comments, :use_category, :active, :position, :display_location, :allow_excel_download, :allow_excel_upload, :allow_user_post, :allow_attachments, :max_attachments, :allow_edit, :allow_delete, :allow_print, :require_login, :api_enabled)
  end
end
