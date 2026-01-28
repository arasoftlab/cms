class Admin::ApiSettingsController < Admin::BaseController
  def index
    ApiSetting.ensure_defaults!
    @settings = ApiSetting.all.index_by(&:key)
    @boards = Board.ordered
    @users = User.active.ordered.includes(:roles)
  end
  
  def update
    # API 설정 저장
    ApiSetting::SETTINGS.keys.each do |key|
      ApiSetting.set(key, params[key]) if params[key].present?
    end
    
    # 게시판 API 활성화 설정
    Board.update_all(api_enabled: false)
    if params[:api_boards].present?
      Board.where(id: params[:api_boards]).update_all(api_enabled: true)
    end
    
    redirect_to admin_api_settings_path, notice: "API 설정이 저장되었습니다."
  end
  
  # 사용자 토큰 재발급
  def regenerate_token
    user = User.find(params[:user_id])
    user.regenerate_api_token
    redirect_to admin_api_settings_path, notice: "#{user.name}님의 API 토큰이 재발급되었습니다."
  end
  
  # 사용자 토큰 삭제
  def revoke_token
    user = User.find(params[:user_id])
    user.update(api_token: nil)
    redirect_to admin_api_settings_path, notice: "#{user.name}님의 API 토큰이 삭제되었습니다."
  end
end
