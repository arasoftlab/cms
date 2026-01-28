class Api::BaseController < ActionController::API
  before_action :check_api_enabled!
  before_action :authenticate_api_user!
  
  private
  
  def check_api_enabled!
    unless ApiSetting.api_enabled?
      render json: { error: 'API가 비활성화되어 있습니다.' }, status: :service_unavailable
    end
  end
  
  def authenticate_api_user!
    token = request.headers['Authorization']&.gsub(/^Bearer /, '')
    
    if token.blank?
      render json: { error: '인증 토큰이 필요합니다.' }, status: :unauthorized
      return
    end
    
    @current_api_user = User.find_by(api_token: token)
    
    if @current_api_user.nil?
      render json: { error: '유효하지 않은 토큰입니다.' }, status: :unauthorized
    elsif !@current_api_user.active?
      render json: { error: '비활성화된 계정입니다.' }, status: :forbidden
    end
  end
  
  def current_api_user
    @current_api_user
  end
end
