require 'net/http'
require 'uri'
require 'json'

class Admin::ExternalSitesController < Admin::BaseController
  before_action :set_external_site, only: [:show, :edit, :update, :destroy, :test_connection, :fetch_boards, :create_boards_from_tables, :add_board, :sync_posts]
  
  def index
    @external_sites = ExternalSite.ordered.page(params[:page]).per(20)
  end
  
  # 외부 게시판 표시 설정 페이지
  def display_settings
    @external_boards = ExternalBoard.includes(:external_site).display_ordered
  end
  
  # 외부 게시판 표시 설정 저장
  def update_display_settings
    if params[:boards].present?
      params[:boards].each do |board_id, settings|
        board = ExternalBoard.find_by(id: board_id)
        next unless board
        
        board.update(
          display_enabled: settings[:display_enabled] == '1',
          show_on_dashboard: settings[:show_on_dashboard] == '1',
          custom_title: settings[:custom_title],
          display_location: settings[:display_location],
          display_order: settings[:display_order].to_i,
          max_posts: settings[:max_posts].to_i
        )
      end
    end
    
    redirect_to display_settings_admin_external_sites_path, notice: "표시 설정이 저장되었습니다."
  end
  
  def show
    @external_boards = @external_site.external_boards.ordered
  end
  
  def new
    @external_site = ExternalSite.new
  end
  
  def edit
  end
  
  def create
    @external_site = ExternalSite.new(external_site_params)
    
    if @external_site.save
      redirect_to admin_external_site_path(@external_site), notice: "외부 사이트가 등록되었습니다."
    else
      render :new, status: :unprocessable_entity
    end
  end
  
  def update
    if @external_site.update(external_site_params)
      redirect_to admin_external_site_path(@external_site), notice: "외부 사이트가 수정되었습니다."
    else
      render :edit, status: :unprocessable_entity
    end
  end
  
  def destroy
    @external_site.destroy
    redirect_to admin_external_sites_path, notice: "외부 사이트가 삭제되었습니다."
  end
  
  # 연결 테스트
  def test_connection
    result = @external_site.test_connection
    
    if result[:success]
      redirect_to admin_external_site_path(@external_site), notice: "연결 성공! 토큰이 발급되었습니다."
    else
      redirect_to admin_external_site_path(@external_site), alert: "연결 실패: #{result[:error]}"
    end
  end
  
  # AJAX 연결 테스트 (폼에서 사용)
  def test_connection_ajax
    debug_info = []
    
    # 저장된 외부 사이트 정보로 테스트
    if params[:external_site_id].present?
      site = ExternalSite.find_by(id: params[:external_site_id])
      unless site
        render json: { success: false, error: '외부 사이트를 찾을 수 없습니다.' }
        return
      end
      
      url = site.api_url
      login_api_path = site.login_api_path.presence || '/api/login'
      login_api_path = "/#{login_api_path}" unless login_api_path.start_with?('/')
      login_id = site.login_id
      password = site.login_password
      login_type = site.login_type || 'json_api'
      login_id_field = site.login_id_field.presence || 'mb_id'
      login_password_field = site.login_password_field.presence || 'mb_password'
      login_success_indicator = site.login_success_indicator
      
      debug_info << "외부 사이트 ID: #{site.id}"
      debug_info << "사이트 이름: #{site.name}"
    else
      url = params[:url]&.chomp('/')
      login_api_path = params[:login_api_path].presence || '/api/login'
      login_api_path = "/#{login_api_path}" unless login_api_path.start_with?('/')
      login_id = params[:login_id]
      password = params[:password]
      login_type = params[:login_type] || 'json_api'
      login_id_field = params[:login_id_field].presence || 'mb_id'
      login_password_field = params[:login_password_field].presence || 'mb_password'
      login_success_indicator = params[:login_success_indicator]
    end
    
    debug_info << "URL: #{url}"
    debug_info << "로그인 방식: #{login_type == 'html_form' ? 'HTML 폼' : 'JSON API'}"
    debug_info << "Login Path: #{login_api_path}"
    debug_info << "Login ID: #{login_id}"
    debug_info << "Password: #{password.present? ? '입력됨' : '미입력'}"
    
    if url.blank? || login_id.blank? || password.blank?
      render json: { success: false, error: '모든 필드를 입력하세요.', debug: debug_info }
      return
    end
    
    api_url = "#{url}#{login_api_path}"
    debug_info << "Full URL: #{api_url}"
    
    begin
      debug_info << "요청 전송 중..."
      
      uri = URI.parse(api_url)
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = (uri.scheme == 'https')
      http.open_timeout = 10
      http.read_timeout = 10
      
      debug_info << "요청 호스트: #{uri.host}:#{uri.port}"
      debug_info << "SSL: #{http.use_ssl?}"
      
      if login_type == 'html_form'
        # HTML 폼 방식 로그인 (그누보드 등)
        debug_info << "HTML 폼 로그인 시도..."
        debug_info << "아이디 필드: #{login_id_field}"
        debug_info << "비밀번호 필드: #{login_password_field}"
        
        request = Net::HTTP::Post.new(uri.path)
        request['Content-Type'] = 'application/x-www-form-urlencoded'
        request['User-Agent'] = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'
        
        # 폼 데이터 구성
        form_data = {
          login_id_field => login_id,
          login_password_field => password
        }
        request.body = URI.encode_www_form(form_data)
        debug_info << "폼 데이터: #{login_id_field}=#{login_id}, #{login_password_field}=***"
        
        response = http.request(request)
        
        debug_info << "HTTP 상태: #{response.code}"
        debug_info << "Content-Type: #{response['Content-Type']}"
        
        # 쿠키 확인
        cookies = response.get_fields('Set-Cookie')
        if cookies.present?
          debug_info << "쿠키 수신: #{cookies.size}개"
          cookies.each { |c| debug_info << "  - #{c.split(';').first}" }
        end
        
        # 인코딩 처리
        response_body = response.body.to_s
        charset = response['Content-Type']&.match(/charset=([^\s;]+)/i)&.[](1) || 'UTF-8'
        debug_info << "응답 인코딩: #{charset}"
        
        if charset.downcase == 'euc-kr'
          response_body = response_body.force_encoding('EUC-KR').encode('UTF-8', invalid: :replace, undef: :replace)
        else
          response_body = response_body.force_encoding('UTF-8')
          response_body = response_body.encode('UTF-8', invalid: :replace, undef: :replace, replace: '?')
        end
        
        debug_info << "응답 본문 (처음 300자): #{response_body[0..300]}"
        
        # 로그인 성공 판단
        success = false
        
        # 리다이렉트 확인
        if response.code.to_i == 302 || response.code.to_i == 301
          debug_info << "리다이렉트 감지: #{response['Location']}"
          success = true
        # 쿠키 설정 확인
        elsif cookies.present? && cookies.any? { |c| c.include?('PHPSESSID') || c.include?('ss_mb_id') }
          debug_info << "로그인 쿠키 감지"
          success = true
        # 성공 판단 문자열 확인
        elsif login_success_indicator.present? && response_body.include?(login_success_indicator)
          debug_info << "성공 문자열 '#{login_success_indicator}' 감지"
          success = true
        # location.replace 또는 location.href 확인 (그누보드 방식)
        elsif response_body.include?('location.replace') || response_body.include?('location.href')
          debug_info << "JavaScript 리다이렉트 감지"
          success = true
        # 오류 메시지 확인
        elsif response_body.include?('비밀번호') && response_body.include?('일치')
          debug_info << "로그인 실패 메시지 감지"
          success = false
        elsif response_body.include?('alert(')
          alert_match = response_body.match(/alert\(['"]([^'"]+)['"]\)/)
          if alert_match
            debug_info << "알림 메시지: #{alert_match[1]}"
          end
          success = false
        end
        
        if success
          render json: { 
            success: true, 
            message: "HTML 폼 로그인 성공!",
            user: { name: login_id },
            debug: debug_info
          }
        else
          render json: { 
            success: false, 
            error: "로그인 실패 (응답에서 성공 지표를 찾을 수 없음)",
            debug: debug_info
          }
        end
      else
        # JSON API 방식 로그인
        request = Net::HTTP::Post.new(uri.path)
        request['Content-Type'] = 'application/json'
        request.body = { id: login_id, password: password }.to_json
        
        response = http.request(request)
        
        debug_info << "HTTP 상태: #{response.code}"
        
        # 인코딩 처리
        response_body = response.body.to_s.force_encoding('UTF-8')
        response_body = response_body.encode('UTF-8', invalid: :replace, undef: :replace, replace: '?')
        
        debug_info << "Content-Type: #{response['Content-Type']}"
        debug_info << "응답 본문: #{response_body[0..300]}"
        
        # JSON 응답인지 확인
        content_type = response['Content-Type'].to_s.downcase
        unless content_type.include?('json')
          debug_info << "경고: JSON 응답이 아닙니다!"
          
          # HTML에서 title 태그 추출
          if response_body.include?('<title>')
            title_match = response_body.match(/<title>([^<]*)<\/title>/i)
            page_title = title_match ? title_match[1].strip : nil
            debug_info << "페이지 제목: #{page_title}" if page_title.present?
          end
          
          # HTML 태그 제거한 텍스트 미리보기
          text_preview = response_body.gsub(/<[^>]+>/, ' ').gsub(/\s+/, ' ').strip[0..200]
          debug_info << "텍스트 미리보기: #{text_preview}"
          
          error_msg = "서버가 HTML 페이지를 반환했습니다."
          error_msg += " 로그인 방식을 'HTML 폼'으로 변경해 보세요."
          
          render json: { 
            success: false, 
            error: error_msg, 
            debug: debug_info 
          }
          return
        end
        
        if response.code.to_i == 200
          parsed = JSON.parse(response_body)
          debug_info << "파싱 성공"
          
          if parsed['success']
            user_info = parsed['user']
            render json: { 
              success: true, 
              message: "연결 성공!",
              user: user_info,
              debug: debug_info
            }
          else
            render json: { 
              success: false, 
              error: parsed['error'] || '로그인 실패 (success=false)',
              debug: debug_info
            }
          end
        else
          debug_info << "HTTP 오류 응답"
          render json: { 
            success: false, 
            error: "HTTP #{response.code}: #{response.message}",
            debug: debug_info
          }
        end
      end
    rescue Net::OpenTimeout
      debug_info << "예외: 연결 시간 초과"
      render json: { success: false, error: '연결 시간 초과 (서버 응답 없음)', debug: debug_info }
    rescue Net::ReadTimeout
      debug_info << "예외: 읽기 시간 초과"
      render json: { success: false, error: '읽기 시간 초과', debug: debug_info }
    rescue SocketError => e
      debug_info << "예외: SocketError - #{e.message}"
      render json: { success: false, error: "서버에 연결할 수 없습니다: #{e.message}", debug: debug_info }
    rescue Errno::ECONNREFUSED => e
      debug_info << "예외: 연결 거부됨"
      render json: { success: false, error: '연결이 거부되었습니다 (서버가 실행 중인지 확인하세요)', debug: debug_info }
    rescue JSON::ParserError => e
      debug_info << "예외: JSON 파싱 오류 - #{e.message}"
      debug_info << "Content-Type: #{response['Content-Type'] rescue 'unknown'}"
      body_preview = response_body.to_s[0..500] rescue response&.body.to_s[0..500]
      debug_info << "응답 본문 미리보기:"
      debug_info << body_preview
      render json: { success: false, error: "응답이 JSON 형식이 아닙니다. (HTML 페이지일 수 있음)", debug: debug_info }
    rescue => e
      debug_info << "예외: #{e.class.name} - #{e.message}"
      render json: { success: false, error: "#{e.class.name}: #{e.message}", debug: debug_info }
    end
  end
  
  # 게시판 목록 가져오기 (API)
  def fetch_boards
    result = @external_site.fetch_boards
    
    if result[:success]
      redirect_to admin_external_site_path(@external_site), notice: "#{result[:count]}개의 게시판을 가져왔습니다."
    else
      redirect_to admin_external_site_path(@external_site), alert: "게시판 가져오기 실패: #{result[:error]}"
    end
  end
  
  # 테이블 설정에서 게시판 생성 (그누보드)
  def create_boards_from_tables
    if @external_site.gnuboard_tables.blank?
      redirect_to admin_external_site_path(@external_site), alert: "게시판 테이블 목록이 설정되지 않았습니다."
      return
    end
    
    created_count = 0
    @external_site.gnuboard_tables.each_line do |line|
      line = line.strip
      next if line.blank?
      
      parts = line.split(':', 2)
      identifier = parts[0].strip
      name = parts[1]&.strip || identifier
      
      next if identifier.blank?
      
      board = @external_site.external_boards.find_or_initialize_by(identifier: identifier)
      if board.new_record?
        board.name = name
        board.board_type = 'board'
        board.active = true
        if board.save
          created_count += 1
        end
      end
    end
    
    redirect_to admin_external_site_path(@external_site), notice: "#{created_count}개의 게시판이 생성되었습니다."
  end
  
  # 게시판 수동 추가
  def add_board
    board_params = params.require(:board).permit(:name, :identifier, :board_type, :description)
    board = @external_site.external_boards.new(board_params)
    board.active = true
    
    if board.save
      redirect_to admin_external_site_path(@external_site), notice: "게시판 '#{board.name}'이(가) 추가되었습니다."
    else
      redirect_to admin_external_site_path(@external_site), alert: "게시판 추가 실패: #{board.errors.full_messages.join(', ')}"
    end
  end
  
  # 그누보드 스크래핑 테스트 (AJAX)
  def test_scraping
    require 'nokogiri'
    
    debug_info = []
    
    site = ExternalSite.find_by(id: params[:external_site_id])
    unless site
      render json: { success: false, error: '외부 사이트를 찾을 수 없습니다.' }
      return
    end
    
    board_id = params[:board_id]
    board_list_path = params[:board_list_path] || '/bbs/board.php?bo_table={board_id}'
    post_list_selector = params[:post_list_selector] || '.bo_tit a'
    post_title_selector = params[:post_title_selector] || '.bo_tit a'
    post_date_selector = params[:post_date_selector] || '.td_datetime'
    post_author_selector = params[:post_author_selector] || '.sv_member'
    post_id_pattern = params[:post_id_pattern] || 'wr_id=(\d+)'
    
    debug_info << "사이트: #{site.name}"
    debug_info << "게시판 ID: #{board_id}"
    
    # 게시판 URL 생성
    board_url = "#{site.api_url}#{board_list_path.gsub('{board_id}', board_id)}"
    debug_info << "게시판 URL: #{board_url}"
    
    begin
      # 로그인 세션 필요시 쿠키 사용
      uri = URI.parse(board_url)
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = (uri.scheme == 'https')
      http.open_timeout = 10
      http.read_timeout = 15
      
      request = Net::HTTP::Get.new(uri.request_uri)
      request['User-Agent'] = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'
      request['Cookie'] = site.session_cookie if site.respond_to?(:session_cookie) && site.session_cookie.present?
      
      debug_info << "요청 전송 중..."
      response = http.request(request)
      debug_info << "HTTP 상태: #{response.code}"
      
      # 인코딩 처리
      response_body = response.body.to_s
      charset = response['Content-Type']&.match(/charset=([^\s;]+)/i)&.[](1) || 'UTF-8'
      debug_info << "응답 인코딩: #{charset}"
      
      if charset.downcase == 'euc-kr'
        response_body = response_body.force_encoding('EUC-KR').encode('UTF-8', invalid: :replace, undef: :replace)
      else
        response_body = response_body.force_encoding('UTF-8')
        response_body = response_body.encode('UTF-8', invalid: :replace, undef: :replace, replace: '?')
      end
      
      # HTML 파싱
      doc = Nokogiri::HTML(response_body)
      debug_info << "HTML 파싱 완료"
      
      # 게시글 목록 추출
      posts = []
      
      # 제목 링크 찾기
      doc.css(post_list_selector).each do |element|
        title = element.text.strip
        href = element['href']
        
        next if title.blank? || href.blank?
        
        # 게시글 ID 추출
        post_id = nil
        if href =~ /#{post_id_pattern}/
          post_id = $1
        end
        
        posts << {
          id: post_id,
          title: title[0..50],
          url: href
        }
      end
      
      debug_info << "추출된 게시글 수: #{posts.size}"
      
      if posts.any?
        # 첫 3개만 표시
        sample_posts = posts.first(3)
        debug_info << "샘플 게시글:"
        sample_posts.each_with_index do |post, idx|
          debug_info << "  #{idx + 1}. [#{post[:id]}] #{post[:title]}"
        end
        
        render json: { 
          success: true, 
          message: "#{posts.size}개의 게시글을 찾았습니다.",
          data: { posts: sample_posts, total: posts.size },
          debug: debug_info
        }
      else
        debug_info << "게시글을 찾을 수 없습니다."
        debug_info << "사용된 선택자: #{post_list_selector}"
        debug_info << "HTML 미리보기: #{response_body[0..500]}"
        
        render json: { 
          success: false, 
          error: "게시글을 찾을 수 없습니다. CSS 선택자를 확인하세요.",
          debug: debug_info
        }
      end
      
    rescue => e
      debug_info << "예외: #{e.class.name} - #{e.message}"
      render json: { success: false, error: e.message, debug: debug_info }
    end
  end
  
  # API 엔드포인트 테스트 (AJAX)
  def test_api_endpoint
    debug_info = []
    
    site = ExternalSite.find_by(id: params[:external_site_id])
    
    unless site
      render json: { success: false, error: '외부 사이트를 찾을 수 없습니다.' }
      return
    end
    
    api_type = params[:api_type]
    api_path = params[:api_path].to_s
    api_path = "/#{api_path}" unless api_path.start_with?('/')
    api_params = params[:params] || {}
    
    debug_info << "사이트: #{site.name}"
    debug_info << "API 유형: #{api_type}"
    debug_info << "API 경로: #{api_path}"
    debug_info << "전체 URL: #{site.api_url}#{api_path}"
    
    # 토큰 확인
    begin
      site.ensure_token!
      debug_info << "인증 토큰: 유효"
    rescue => e
      debug_info << "인증 실패: #{e.message}"
      render json: { success: false, error: "인증 실패: #{e.message}", debug: debug_info }
      return
    end
    
    # API 요청
    begin
      debug_info << "API 요청 시작..."
      result = site.api_request(:get, api_path, api_params.to_unsafe_h)
      debug_info << "응답 성공: #{result[:success]}"
      
      if result[:success]
        data = result[:data]
        message = case api_type
                  when 'boards'
                    boards = data['boards'] || []
                    "#{boards.size}개의 게시판을 찾았습니다."
                  when 'posts'
                    posts = data['posts'] || []
                    "#{posts.size}개의 게시글을 찾았습니다."
                  when 'post'
                    "게시글 정보를 가져왔습니다."
                  else
                    "응답 성공"
                  end
        
        render json: { success: true, message: message, data: data, debug: debug_info }
      else
        debug_info << "오류: #{result[:error]}"
        render json: { success: false, error: result[:error] || '요청 실패', debug: debug_info }
      end
    rescue => e
      debug_info << "예외: #{e.message}"
      render json: { success: false, error: e.message, debug: debug_info }
    end
  end
  
  # 전체 외부 사이트 게시글 동기화
  def sync_all
    total_synced = 0
    errors = []
    
    ExternalSite.active.each do |site|
      site.external_boards.active.each do |board|
        begin
          result = board.sync_all_posts
          if result[:success]
            total_synced += result[:total_synced].to_i
          else
            errors << "#{site.name}/#{board.name}: #{result[:error]}"
          end
        rescue => e
          errors << "#{site.name}/#{board.name}: #{e.message}"
        end
      end
    end
    
    if errors.empty?
      redirect_to admin_external_sites_path, notice: "전체 동기화 완료! #{total_synced}개 게시글 동기화됨"
    else
      redirect_to admin_external_sites_path, alert: "동기화 완료 (#{total_synced}개 동기화, 오류: #{errors.first(3).join(', ')})"
    end
  end
  
  # 특정 사이트 게시글 동기화
  def sync_posts
    total_synced = 0
    errors = []
    
    @external_site.external_boards.active.each do |board|
      begin
        result = board.sync_all_posts
        if result[:success]
          total_synced += result[:total_synced].to_i
        else
          errors << "#{board.name}: #{result[:error]}"
        end
      rescue => e
        errors << "#{board.name}: #{e.message}"
      end
    end
    
    if errors.empty?
      redirect_to admin_external_site_path(@external_site), notice: "동기화 완료! #{total_synced}개 게시글 동기화됨"
    else
      redirect_to admin_external_site_path(@external_site), alert: "동기화 완료 (#{total_synced}개, 오류: #{errors.join(', ')})"
    end
  end
  
  private
  
  def set_external_site
    @external_site = ExternalSite.find(params[:id])
  end
  
  def external_site_params
    params.require(:external_site).permit(
      :name, :url, :login_api_path, :login_id, :login_password, :description, :active, 
      :use_api, :boards_api_path, :posts_api_path, :post_api_path, 
      :login_type, :login_id_field, :login_password_field, :login_success_indicator,
      :data_fetch_type, :board_list_path, :board_list_selector, 
      :post_list_selector, :post_title_selector, :post_link_selector, 
      :post_date_selector, :post_author_selector, :post_content_selector,
      :post_id_pattern, :gnuboard_tables
    )
  end
end
