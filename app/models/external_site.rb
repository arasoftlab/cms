require 'net/http'
require 'uri'
require 'json'

class ExternalSite < ApplicationRecord
  has_many :external_boards, dependent: :destroy
  
  validates :name, presence: true
  validates :url, presence: true
  
  before_validation :set_api_url
  
  # URL에서 API URL 자동 생성
  def set_api_url
    if url.present? && api_url.blank?
      self.api_url = url.chomp('/')
    end
  end
  
  scope :active, -> { where(active: true) }
  scope :ordered, -> { order(name: :asc) }
  
  # 비밀번호 암호화 (간단한 Base64)
  def login_password=(value)
    # 빈 값이면 기존 값 유지 (편집 시)
    return if value.blank?
    self.login_password_encrypted = Base64.strict_encode64(value)
  end
  
  def login_password
    return nil if login_password_encrypted.blank?
    Base64.strict_decode64(login_password_encrypted)
  rescue
    nil
  end
  
  # 로그인 API 전체 경로
  def full_login_api_url
    path = login_api_path.presence || '/api/login'
    path = "/#{path}" unless path.start_with?('/')
    "#{api_url}#{path}"
  end
  
  # API 연결 테스트
  def test_connection
    return { success: false, error: '로그인 정보가 없습니다.' } if login_id.blank?
    
    begin
      if login_type == 'html_form'
        # HTML 폼 로그인 (그누보드 등)
        result = test_html_form_login
      else
        # JSON API 로그인
        result = test_api_login
      end
      
      if result[:success]
        update(
          last_connected_at: Time.current,
          last_error: nil
        )
      else
        update(last_error: result[:error])
      end
      
      result
    rescue => e
      update(last_error: e.message)
      { success: false, error: e.message }
    end
  end
  
  # JSON API 로그인 테스트
  def test_api_login
    response = http_post(full_login_api_url, { id: login_id, password: login_password })
    
    if response[:success] && response[:data].is_a?(Hash) && response[:data]['success']
      update(api_token: response[:data]['token'])
      { success: true, message: '연결 성공' }
    else
      error = response[:data].is_a?(Hash) ? response[:data]['error'] : nil
      error ||= response[:error] || '연결 실패'
      { success: false, error: error }
    end
  end
  
  # HTML 폼 로그인 테스트 (그누보드 등)
  def test_html_form_login
    uri = URI.parse(full_login_api_url)
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = (uri.scheme == 'https')
    http.open_timeout = 10
    http.read_timeout = 10
    
    all_cookies = []
    
    # 1단계: 로그인 페이지에서 초기 세션 쿠키 획득
    begin
      login_page_uri = URI.parse("#{api_url}/bbs/login.php")
      get_request = Net::HTTP::Get.new(login_page_uri.path)
      get_request['User-Agent'] = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'
      
      get_response = http.request(get_request)
      initial_cookies = get_response.get_fields('Set-Cookie')
      if initial_cookies.present?
        all_cookies += initial_cookies.map { |c| c.split(';').first }
      end
    rescue => e
      # 로그인 페이지 접근 실패시 무시하고 계속 진행
    end
    
    # 2단계: 세션 쿠키와 함께 로그인 POST
    request = Net::HTTP::Post.new(uri.path.presence || '/')
    request['Content-Type'] = 'application/x-www-form-urlencoded'
    request['User-Agent'] = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'
    request['Cookie'] = all_cookies.join('; ') if all_cookies.present?
    
    id_field = login_id_field.presence || 'mb_id'
    pw_field = login_password_field.presence || 'mb_password'
    
    form_data = { id_field => login_id, pw_field => login_password }
    request.body = URI.encode_www_form(form_data)
    
    response = http.request(request)
    
    # 인코딩 처리
    body = response.body.to_s
    charset = response['Content-Type']&.match(/charset=([^\s;]+)/i)&.[](1) || 'UTF-8'
    if charset.downcase == 'euc-kr'
      body = body.force_encoding('EUC-KR').encode('UTF-8', invalid: :replace, undef: :replace)
    else
      body = body.force_encoding('UTF-8').encode('UTF-8', invalid: :replace, undef: :replace, replace: '?')
    end
    
    # 로그인 후 추가 쿠키 수집
    login_cookies = response.get_fields('Set-Cookie')
    if login_cookies.present?
      all_cookies += login_cookies.map { |c| c.split(';').first }
    end
    
    # 로그인 성공 판단
    success = false
    
    if response.code.to_i == 302 || response.code.to_i == 301
      success = true
    elsif all_cookies.any? { |c| c.include?('PHPSESSID') || c.include?('ss_mb_id') }
      success = true
    elsif login_success_indicator.present? && body.include?(login_success_indicator)
      success = true
    elsif body.include?('location.replace') || body.include?('location.href')
      success = true
    end
    
    if success
      # 모든 쿠키 저장 (중복 제거)
      final_cookie = all_cookies.uniq.join('; ')
      update(api_token: final_cookie)
      { success: true, message: 'HTML 폼 로그인 성공' }
    else
      { success: false, error: '로그인 실패 (응답에서 성공 지표를 찾을 수 없음)' }
    end
  end
  
  # 인증된 API 요청
  def api_request(method, endpoint, params = {})
    ensure_token!
    
    case method.to_s.downcase
    when 'get'
      http_get("#{api_url}#{endpoint}", params)
    when 'post'
      http_post("#{api_url}#{endpoint}", params)
    end
  end
  
  private
  
  def http_get(url, params = {})
    uri = URI.parse(url)
    uri.query = URI.encode_www_form(params) if params.present?
    
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = (uri.scheme == 'https')
    http.open_timeout = 10
    http.read_timeout = 30
    
    request = Net::HTTP::Get.new(uri)
    request['Content-Type'] = 'application/json'
    request['Authorization'] = "Bearer #{api_token}" if api_token.present?
    
    response = http.request(request)
    parse_response(response)
  end
  
  def http_post(url, body = {})
    uri = URI.parse(url)
    
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = (uri.scheme == 'https')
    http.open_timeout = 10
    http.read_timeout = 30
    
    request = Net::HTTP::Post.new(uri.path)
    request['Content-Type'] = 'application/json'
    request['Authorization'] = "Bearer #{api_token}" if api_token.present?
    request.body = body.to_json
    
    response = http.request(request)
    parse_response(response)
  end
  
  def parse_response(response)
    # 인코딩 처리
    body = response.body.to_s.force_encoding('UTF-8')
    body = body.encode('UTF-8', invalid: :replace, undef: :replace, replace: '?')
    
    # JSON 응답인지 확인
    content_type = response['Content-Type'].to_s.downcase
    unless content_type.include?('json')
      # HTML 태그 제거한 텍스트 미리보기
      text_preview = body.gsub(/<[^>]+>/, ' ').gsub(/\s+/, ' ').strip[0..100]
      return { success: false, error: "서버가 HTML 페이지를 반환했습니다: #{text_preview}", data: {} }
    end
    
    if response.code.to_i == 200
      parsed = JSON.parse(body)
      { success: true, data: parsed || {} }
    else
      parsed_data = begin
        JSON.parse(body)
      rescue
        {}
      end
      { success: false, error: "HTTP #{response.code}", data: parsed_data || {} }
    end
  rescue JSON::ParserError => e
    { success: false, error: "JSON 파싱 오류: #{e.message}", data: {} }
  end
  
  # 토큰 확인 및 재발급
  def ensure_token!
    if api_token.blank? || token_expired?
      result = test_connection
      raise "인증 실패: #{result[:error]}" unless result[:success]
    end
  end
  
  def token_expired?
    token_expires_at.present? && token_expires_at < Time.current
  end
  
  # 게시판 목록 API 경로
  def get_boards_api_path
    path = boards_api_path.presence || '/api/boards'
    path = "/#{path}" unless path.start_with?('/')
    path
  end
  
  # 게시글 목록 API 경로
  def get_posts_api_path(board_identifier)
    path = posts_api_path.presence || '/api/boards/{board_id}/posts'
    path = "/#{path}" unless path.start_with?('/')
    path.gsub('{board_id}', board_identifier.to_s)
  end
  
  # 게시글 상세 API 경로
  def get_post_api_path(post_id)
    path = post_api_path.presence || '/api/posts/{post_id}'
    path = "/#{path}" unless path.start_with?('/')
    path.gsub('{post_id}', post_id.to_s)
  end
  
  # 게시판 목록 가져오기
  def fetch_boards
    response = api_request(:get, get_boards_api_path)
    
    if response[:success] && response[:data]['success']
      boards_data = response[:data]['boards'] || []
      
      boards_data.each do |board_data|
        board = external_boards.find_or_initialize_by(identifier: board_data['identifier'])
        board.update(
          remote_id: board_data['id'],
          name: board_data['name'],
          description: board_data['description'],
          board_type: board_data['board_type']
        )
      end
      
      { success: true, count: boards_data.size }
    else
      { success: false, error: response[:data]['error'] || response[:error] || '게시판 목록을 가져올 수 없습니다.' }
    end
  rescue => e
    { success: false, error: e.message }
  end
end
