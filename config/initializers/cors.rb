# CORS 설정 - 외부 사이트에서 API 호출 허용
Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    # 모든 도메인 허용 (프로덕션에서는 특정 도메인만 허용하도록 변경 권장)
    origins '*'
    
    resource '/api/*',
      headers: :any,
      methods: [:get, :post, :put, :patch, :delete, :options, :head],
      expose: ['Authorization']
  end
end
