class ExternalBoard < ApplicationRecord
  belongs_to :external_site
  has_many :external_posts, dependent: :destroy
  
  validates :name, presence: true
  validates :identifier, presence: true, uniqueness: { scope: :external_site_id }
  
  scope :active, -> { where(active: true) }
  scope :sync_enabled, -> { where(sync_enabled: true) }
  scope :ordered, -> { order(name: :asc) }
  scope :display_enabled, -> { where(display_enabled: true) }
  scope :for_dashboard, -> { where(show_on_dashboard: true, display_enabled: true) }
  scope :for_location, ->(location) { where(display_location: location, display_enabled: true) }
  scope :display_ordered, -> { order(display_order: :asc, name: :asc) }
  
  # 표시 제목 (custom_title이 있으면 사용, 없으면 name 사용)
  def display_title
    custom_title.presence || name
  end
  
  # 표시할 게시글 목록
  def display_posts
    external_posts.ordered.limit(max_posts || 10)
  end
  
  # 게시글 동기화
  def sync_posts(page: 1, per_page: 50)
    if external_site.data_fetch_type == 'scraping'
      sync_posts_by_scraping(page: page)
    else
      sync_posts_by_api(page: page, per_page: per_page)
    end
  rescue => e
    { success: false, error: e.message }
  end
  
  # API 방식 게시글 동기화
  def sync_posts_by_api(page: 1, per_page: 50)
    api_path = external_site.get_posts_api_path(identifier)
    response = external_site.api_request(:get, api_path, {
      page: page,
      per_page: per_page
    })
    
    if response[:success] && response[:data]['success']
      posts_data = response[:data]['posts'] || []
      
      posts_data.each do |post_data|
        post = external_posts.find_or_initialize_by(remote_id: post_data['id'])
        post.update(
          title: post_data['title'],
          content: post_data['content'],
          author_name: post_data['author_name'],
          category: post_data['category'],
          view_count: post_data['view_count'] || 0,
          remote_created_at: post_data['created_at'],
          remote_updated_at: post_data['updated_at']
        )
      end
      
      update(
        last_synced_at: Time.current,
        cached_post_count: external_posts.count
      )
      
      pagination = response[:data]['pagination'] || {}
      {
        success: true,
        synced: posts_data.size,
        total_pages: pagination['total_pages'] || 1,
        current_page: pagination['current_page'] || 1
      }
    else
      { success: false, error: response[:data]['error'] || response[:error] || '게시글을 가져올 수 없습니다.' }
    end
  end
  
  # 스크래핑 방식 게시글 동기화 (그누보드)
  def sync_posts_by_scraping(page: 1)
    require 'nokogiri'
    require 'net/http'
    require 'uri'
    
    # 먼저 로그인 시도 (세션 갱신)
    login_result = external_site.test_connection
    unless login_result[:success]
      return { success: false, error: "로그인 실패: #{login_result[:error]}" }
    end
    
    # 게시판 URL 생성
    board_path = external_site.board_list_path.presence || '/bbs/board.php?bo_table={board_id}'
    board_url = "#{external_site.api_url}#{board_path.gsub('{board_id}', identifier)}"
    board_url += "&page=#{page}" if page > 1
    
    uri = URI.parse(board_url)
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = (uri.scheme == 'https')
    http.open_timeout = 10
    http.read_timeout = 15
    
    # 쿠키 새로고침
    external_site.reload
    
    request = Net::HTTP::Get.new(uri.request_uri)
    request['User-Agent'] = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'
    request['Cookie'] = external_site.api_token if external_site.api_token.present?
    
    response = http.request(request)
    
    # 로그인 리다이렉트 체크
    body_preview = response.body.to_s[0..200]
    if body_preview.include?('login.php') || body_preview.include?('location.replace')
      return { success: false, error: "로그인이 필요합니다. 세션이 유효하지 않습니다." }
    end
    
    # 인코딩 처리
    body = response.body.to_s
    charset = response['Content-Type']&.match(/charset=([^\s;]+)/i)&.[](1) || 'UTF-8'
    if charset.downcase == 'euc-kr'
      body = body.force_encoding('EUC-KR').encode('UTF-8', invalid: :replace, undef: :replace)
    else
      body = body.force_encoding('UTF-8').encode('UTF-8', invalid: :replace, undef: :replace, replace: '?')
    end
    
    # HTML 파싱
    doc = Nokogiri::HTML(body)
    
    # 게시글 목록 추출
    post_selector = external_site.post_list_selector.presence || '.bo_tit a'
    post_id_pattern = external_site.post_id_pattern.presence || 'wr_id=(\d+)'
    
    posts_found = 0
    
    doc.css(post_selector).each do |element|
      title = element.text.strip
      href = element['href']
      
      next if title.blank? || href.blank?
      
      # 댓글 수 링크 필터링 (예: "(1)", "(23)" 등)
      next if title =~ /^\(\d+\)$/
      
      # 제목이 너무 짧은 경우 건너뛰기
      next if title.length < 3
      
      # 게시글 ID 추출
      remote_id = nil
      if href =~ /#{post_id_pattern}/
        remote_id = $1
      end
      
      next if remote_id.blank?
      
      # 게시글 저장
      post = external_posts.find_or_initialize_by(remote_id: remote_id)
      post.title = title
      post.remote_url = href.start_with?('http') ? href : "#{external_site.api_url}#{href.sub(/^\.\./, '')}"
      
      # 부모 요소에서 추가 정보 추출 시도
      parent_row = element.ancestors('tr').first || element.ancestors('li').first || element.ancestors('div').first
      if parent_row
        # 날짜 추출 - 여러 selector 시도
        date_selectors = [
          external_site.post_date_selector.presence,
          '.td_datetime',
          '.td_date',
          '.datetime',
          '.date',
          'td:last-child',
          'td:nth-child(4)',
          '.mw_basic_list_datetime'
        ].compact
        
        date_selectors.each do |sel|
          date_elem = parent_row.at_css(sel)
          if date_elem
            date_text = date_elem.text.strip
            parsed_date = parse_date(date_text)
            if parsed_date
              post.remote_created_at = parsed_date
              break
            end
          end
        end
        
        # 작성자 추출 - 여러 selector 시도
        author_selectors = [
          external_site.post_author_selector.presence,
          '.sv_member',
          '.member',
          '.td_name',
          '.name',
          '.mw_basic_list_name'
        ].compact
        
        author_selectors.each do |sel|
          author_elem = parent_row.at_css(sel)
          if author_elem && author_elem.text.strip.present?
            post.author_name = author_elem.text.strip
            break
          end
        end
      end
      
      if post.save
        posts_found += 1
      end
    end
    
    # 페이지네이션 정보 추출 - 모든 링크에서 page= 파라미터 검색
    total_pages = 1
    
    doc.css('a').each do |link|
      href = link['href'].to_s
      if href =~ /page=(\d+)/
        page_num = $1.to_i
        total_pages = page_num if page_num > total_pages
      end
    end
    
    update(
      last_synced_at: Time.current,
      cached_post_count: external_posts.count
    )
    
    {
      success: true,
      synced: posts_found,
      total_pages: total_pages,
      current_page: page
    }
  end
  
  # 전체 게시글 동기화
  def sync_all_posts
    if external_site.data_fetch_type == 'scraping'
      # 스크래핑: 모든 페이지 순회
      total_synced = 0
      current_page = 1
      max_pages = 200  # 무한루프 방지
      
      loop do
        result = sync_posts(page: current_page)
        break unless result[:success]
        
        total_synced += result[:synced].to_i
        
        # 더 이상 페이지가 없거나 최대 페이지 도달
        break if current_page >= result[:total_pages]
        break if current_page >= max_pages
        break if result[:synced].to_i == 0  # 게시글이 없으면 중단
        
        current_page += 1
        sleep(0.5)  # 서버 부하 방지
      end
      
      { success: true, total_synced: total_synced, pages_synced: current_page }
    else
      # API 방식
      page = 1
      total_synced = 0
      
      loop do
        result = sync_posts(page: page, per_page: 100)
        break unless result[:success]
        
        total_synced += result[:synced]
        break if page >= result[:total_pages]
        page += 1
      end
      
      { success: true, total_synced: total_synced }
    end
  rescue => e
    { success: false, error: e.message }
  end
  
  # 동기화 필요 여부 확인
  def needs_sync?
    return true if last_synced_at.nil?
    interval = sync_interval.present? ? sync_interval : 60
    last_synced_at < interval.minutes.ago
  end
  
  # 원격 게시글 상세 가져오기
  def fetch_remote_post(remote_post_id)
    api_path = external_site.get_post_api_path(remote_post_id)
    response = external_site.api_request(:get, api_path)
    
    if response[:success] && response[:data]['success']
      { success: true, post: response[:data]['post'] }
    else
      { success: false, error: response[:data]['error'] || response[:error] || '게시글을 가져올 수 없습니다.' }
    end
  rescue => e
    { success: false, error: e.message }
  end
  
  private
  
  def parse_date(date_text)
    # 다양한 날짜 형식 파싱
    return nil if date_text.blank?
    
    date_text = date_text.strip
    
    # "26.01.23", "26-01-23", "26/01/23" 형식 (yy.mm.dd)
    if date_text =~ /^(\d{2})[-\.\/](\d{1,2})[-\.\/](\d{1,2})$/
      year = $1.to_i + 2000
      month = $2.to_i
      day = $3.to_i
      return Date.new(year, month, day) rescue nil
    end
    
    # "2026-01-22", "2026.01.22" 형식 (yyyy-mm-dd)
    if date_text =~ /^(\d{4})[-\.\/](\d{1,2})[-\.\/](\d{1,2})/
      return Date.new($1.to_i, $2.to_i, $3.to_i) rescue nil
    end
    
    # "01-22", "01.22", "01/22" 형식 (mm-dd)
    if date_text =~ /^(\d{1,2})[-\.\/](\d{1,2})$/
      month, day = $1.to_i, $2.to_i
      year = Date.today.year
      return Date.new(year, month, day) rescue nil
    end
    
    # "01-22 10:30" 형식 (mm-dd HH:MM)
    if date_text =~ /^(\d{1,2})[-\.\/](\d{1,2})\s+\d/
      month, day = $1.to_i, $2.to_i
      year = Date.today.year
      return Date.new(year, month, day) rescue nil
    end
    
    nil
  end
end
