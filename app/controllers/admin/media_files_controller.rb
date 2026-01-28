class Admin::MediaFilesController < Admin::BaseController
  before_action :set_media_file, only: [:show, :edit, :update, :destroy]

  def index
    @media_files = MediaFile.recent.page(params[:page]).per(24)
  end

  def show
  end

  def new
    @media_file = MediaFile.new
  end

  def edit
  end

  def create
    @media_file = MediaFile.new(media_file_params)

    if @media_file.save
      redirect_to admin_media_files_path, notice: "파일이 업로드되었습니다."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @media_file.update(media_file_params)
      redirect_to admin_media_files_path, notice: "파일 정보가 수정되었습니다."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @media_file.destroy
    redirect_to admin_media_files_path, notice: "파일이 삭제되었습니다."
  end

  # 이미지 업로드 (편집기용)
  def upload_tinymce
    if params[:file].present?
      @media_file = MediaFile.new(
        file: params[:file],
        name: params[:file].original_filename,
        alt_text: params[:file].original_filename
      )
      
      if @media_file.save
        render json: { location: url_for(@media_file.file) }
      else
        render json: { error: @media_file.errors.full_messages.join(', ') }, status: :unprocessable_entity
      end
    else
      render json: { error: '파일이 없습니다.' }, status: :unprocessable_entity
    end
  end

  # 미디어 라이브러리 API (JSON)
  def library
    @media_files = MediaFile.recent.limit(50)
    
    files = @media_files.select { |m| m.file.attached? }.map do |media|
      file_url = url_for(media.file)
      {
        id: media.id,
        name: media.name,
        alt_text: media.alt_text,
        url: file_url,
        thumbnail: file_url,
        content_type: media.file.content_type,
        is_image: media.file.content_type&.start_with?('image/'),
        created_at: media.created_at.strftime("%Y-%m-%d")
      }
    end
    
    render json: { files: files }
  end

  private

  def set_media_file
    @media_file = MediaFile.find(params[:id])
  end

  def media_file_params
    params.require(:media_file).permit(:name, :alt_text, :file)
  end
end
