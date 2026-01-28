class ApiSetting < ApplicationRecord
  validates :key, presence: true, uniqueness: true
  
  # 기본 설정 키
  SETTINGS = {
    'api_enabled' => { default: 'true', description: 'API 활성화 여부' },
    'api_rate_limit' => { default: '100', description: '분당 API 요청 제한 수' },
    'token_expiry_days' => { default: '30', description: '토큰 만료 기간 (일)' },
    'allowed_origins' => { default: '*', description: '허용된 도메인 (쉼표로 구분, *는 모든 도메인)' }
  }.freeze
  
  class << self
    def get(key)
      setting = find_by(key: key)
      setting&.value || SETTINGS.dig(key, :default)
    end
    
    def set(key, value)
      setting = find_or_initialize_by(key: key)
      setting.value = value
      setting.description = SETTINGS.dig(key, :description)
      setting.save
    end
    
    def api_enabled?
      get('api_enabled') == 'true'
    end
    
    def allowed_origins
      get('allowed_origins')&.split(',')&.map(&:strip) || ['*']
    end
    
    def ensure_defaults!
      SETTINGS.each do |key, config|
        find_or_create_by!(key: key) do |s|
          s.value = config[:default]
          s.description = config[:description]
        end
      end
    end
  end
end
