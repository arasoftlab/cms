class Api::AuthController < ActionController::API
  before_action :check_api_enabled!
  
  # POST /api/login
  def login
    # 이메일 또는 아이디로 로그인 지원
    login_param = params[:email] || params[:id]
    user = User.find_by(email: login_param)
    
    if user&.valid_password?(params[:password])
      if user.active?
        # API 토큰이 없으면 생성
        user.regenerate_api_token if user.api_token.blank?
        
        render json: {
          success: true,
          token: user.api_token,
          user: {
            id: user.id,
            email: user.email,
            name: user.name,
            department: user.department,
            position: user.position
          }
        }
      else
        render json: { success: false, error: '비활성화된 계정입니다.' }, status: :forbidden
      end
    else
      render json: { success: false, error: '이메일 또는 비밀번호가 올바르지 않습니다.' }, status: :unauthorized
    end
  end
  
  # POST /api/logout
  def logout
    token = request.headers['Authorization']&.gsub(/^Bearer /, '')
    user = User.find_by(api_token: token)
    
    if user
      user.update(api_token: nil)
      render json: { success: true, message: '로그아웃 되었습니다.' }
    else
      render json: { success: false, error: '유효하지 않은 토큰입니다.' }, status: :unauthorized
    end
  end
  
  # POST /api/refresh_token
  def refresh_token
    token = request.headers['Authorization']&.gsub(/^Bearer /, '')
    user = User.find_by(api_token: token)
    
    if user&.active?
      user.regenerate_api_token
      render json: { success: true, token: user.api_token }
    else
      render json: { success: false, error: '유효하지 않은 토큰입니다.' }, status: :unauthorized
    end
  end
  
  private
  
  def check_api_enabled!
    unless ApiSetting.api_enabled?
      render json: { error: 'API가 비활성화되어 있습니다.' }, status: :service_unavailable
    end
  end
end
