class Admin::ContentBlocksController < Admin::BaseController
  before_action :set_content_block, only: [:show, :edit, :update, :destroy]

  def index
    @content_blocks = ContentBlock.order(:name).page(params[:page]).per(20)
  end

  def show
  end

  def new
    @content_block = ContentBlock.new
  end

  def edit
  end

  def create
    @content_block = ContentBlock.new(content_block_params)

    if @content_block.save
      redirect_to admin_content_blocks_path, notice: "컨텐츠 블록이 생성되었습니다."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @content_block.update(content_block_params)
      redirect_to admin_content_blocks_path, notice: "컨텐츠 블록이 수정되었습니다."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @content_block.destroy
    redirect_to admin_content_blocks_path, notice: "컨텐츠 블록이 삭제되었습니다."
  end

  private

  def set_content_block
    @content_block = ContentBlock.find(params[:id])
  end

  def content_block_params
    params.require(:content_block).permit(:name, :identifier, :content, :block_type)
  end
end
