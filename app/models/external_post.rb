class ExternalPost < ApplicationRecord
  belongs_to :external_board
  
  validates :remote_id, presence: true, uniqueness: { scope: :external_board_id }
  
  scope :recent, -> { order(remote_created_at: :desc) }
  scope :ordered, -> { order(remote_created_at: :desc) }
  
  delegate :external_site, to: :external_board
  
  # 원격 서버에서 최신 데이터 가져오기 (API 방식)
  def refresh!
    result = external_board.fetch_remote_post(remote_id)
    
    if result[:success]
      post_data = result[:post]
      update(
        title: post_data['title'],
        content: post_data['content'],
        author_name: post_data['author_name'],
        category: post_data['category'],
        view_count: post_data['view_count'] || 0,
        remote_updated_at: post_data['updated_at']
      )
      true
    else
      false
    end
  end
  
  # 상세 내용 가져오기 필요 여부
  def needs_content_fetch?
    content.blank? || (updated_at < 1.hour.ago)
  end
  
  # 스크래핑으로 상세 페이지 가져오기
  def fetch_content_by_scraping
    require 'nokogiri'
    require 'net/http'
    
    site = external_site
    board = external_board
    
    # 상세 페이지 URL 구성
    detail_url = build_detail_url
    return { success: false, error: '상세 페이지 URL을 구성할 수 없습니다.' } if detail_url.blank?
    
    # 로그인 세션 확인 및 갱신 (항상 새로 로그인하여 세션 갱신)
    login_result = site.test_connection
    unless login_result[:success]
      return { success: false, error: '로그인 실패: ' + login_result[:error].to_s }
    end
    site.reload
    
    begin
      uri = URI.parse(detail_url)
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = (uri.scheme == 'https')
      http.open_timeout = 10
      http.read_timeout = 15
      
      request = Net::HTTP::Get.new(uri.request_uri)
      request['Cookie'] = site.api_token if site.api_token.present?
      request['User-Agent'] = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'
      request['Accept'] = 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8'
      request['Accept-Language'] = 'ko-KR,ko;q=0.9,en-US;q=0.8,en;q=0.7'
      
      response = http.request(request)
      
      # 인코딩 처리
      body = response.body
      if response['Content-Type']&.include?('euc-kr') || body.include?('charset=euc-kr')
        body = body.force_encoding('EUC-KR').encode('UTF-8', invalid: :replace, undef: :replace, replace: '?')
      else
        body = body.force_encoding('UTF-8').encode('UTF-8', invalid: :replace, undef: :replace, replace: '?')
      end
      
      # HTML 파싱
      doc = Nokogiri::HTML(body)
      
      # 컨텐츠 추출 (여러 selector 시도)
      content_selectors = [
        site.post_content_selector.presence,
        '.mw_basic_view_content',  # 그누보드 mw.basic 스킨
        '#bo_v_con',
        '.bo_v_con', 
        '#bo_v_atc',
        '.bo_v_atc',
        '#bo_v_content',
        '.bo_v_content',
        '.view-content',
        '#view_content',
        '.article-content',
        '#writeContents',
        '.view_content'
      ].compact
      
      content_element = nil
      used_selector = nil
      
      content_selectors.each do |sel|
        content_element = doc.at_css(sel)
        if content_element && content_element.text.strip.length >= 2
          used_selector = sel
          break
        end
      end
      
      if content_element
        # HTML 콘텐츠 정리
        extracted_content = clean_content(content_element, site.url)
        
        # 추가 정보 추출 시도
        extracted_author = nil
        extracted_date = nil
        
        # 작성자 추출
        author_selectors = ['.sv_member', '.member', '.bo_v_name', 'span.name', '.writer']
        author_selectors.each do |sel|
          elem = doc.at_css(sel)
          if elem && elem.text.strip.present?
            extracted_author = elem.text.strip
            break
          end
        end
        
        # 날짜 추출
        date_selectors = [
          '.sv_datetime', '.datetime', '.bo_v_date', 'span.date', '.date',
          '.info_date', '.view_date', '#writedate', '.write_date',
          'time', '[datetime]'
        ]
        date_selectors.each do |sel|
          elem = doc.at_css(sel)
          if elem
            # datetime 속성이 있으면 그것을 먼저 사용
            date_text = elem['datetime'] || elem.text.strip
            if date_text.present?
              extracted_date = parse_datetime(date_text)
              break if extracted_date
            end
          end
        end
        
        # 페이지 전체에서 날짜 패턴 검색 (위에서 못 찾은 경우)
        if extracted_date.nil?
          page_text = doc.text
          # "2026-01-22 10:30:00" 또는 "26-01-22" 패턴
          if page_text =~ /(\d{4}[-\.]\d{2}[-\.]\d{2}(?:\s+\d{2}:\d{2}(?::\d{2})?)?)/
            extracted_date = parse_datetime($1)
          elsif page_text =~ /(\d{2}[-\.]\d{2}[-\.]\d{2})/
            extracted_date = parse_datetime($1)
          end
        end
        
        # 업데이트
        update(
          content: extracted_content,
          author_name: extracted_author || author_name,
          remote_created_at: extracted_date || remote_created_at
        )
        
        { success: true, content: extracted_content }
      else
        # 콘텐츠를 찾지 못한 경우, 전체 body에서 시도
        body_content = doc.at_css('body')
        if body_content
          # 불필요한 부분 제거
          body_content.css('header, footer, nav, aside, script, style, .header, .footer, .sidebar').remove
          extracted_content = clean_content(body_content, site.url)
          
          if extracted_content.length > 50
            update(content: extracted_content)
            return { success: true, content: extracted_content, note: 'body에서 추출' }
          end
        end
        
        { success: false, error: "콘텐츠를 찾을 수 없습니다. 시도한 selectors: #{content_selectors.join(', ')}" }
      end
      
    rescue => e
      { success: false, error: e.message }
    end
  end
  
  # 상세 페이지 URL 구성
  def build_detail_url
    site = external_site
    board = external_board
    
    # remote_url이 이미 전체 URL이면 그대로 사용
    if remote_url.present? && remote_url.start_with?('http')
      return remote_url
    end
    
    # 그누보드 형식 URL 구성
    base_url = site.url.chomp('/')
    "#{base_url}/bbs/board.php?bo_table=#{board.identifier}&wr_id=#{remote_id}"
  end
  
  private
  
  # HTML 콘텐츠 정리
  def clean_content(element, base_url)
    # 불필요한 요소 제거 (스크립트, 스타일, 폼, 네비게이션 등)
    remove_selectors = [
      'script', 'style', 'iframe', 'link', 'meta', 'noscript',
      'form', 'input', 'button', 'select', 'textarea',
      'header', 'footer', 'nav', 'aside',
      '.header', '.footer', '.nav', '.sidebar', '.menu',
      '#header', '#footer', '#nav', '#sidebar', '#menu',
      '#us_container', '#us_form', '#us_admin', '#topmenu',  # 그누보드 특정
      '.logo', '.buttonAccount', '.smenu', '.m_bar',
      '[id*="menu"]', '[class*="menu"]', '[id*="search"]', '[class*="search"]'
    ]
    
    remove_selectors.each do |sel|
      element.css(sel).remove rescue nil
    end
    
    # 이미지 URL 절대경로로 변환
    element.css('img').each do |img|
      src = img['src']
      next if src.blank?
      
      # 로고, 아이콘 등 작은 이미지 제거
      if src.include?('logo') || src.include?('icon') || src.include?('bar.gif') || src.include?('button')
        img.remove
        next
      end
      
      unless src.start_with?('http')
        if src.start_with?('/')
          img['src'] = "#{base_url.chomp('/')}#{src}"
        else
          img['src'] = "#{base_url.chomp('/')}/#{src}"
        end
      end
      
      # 인라인 스타일 제거
      img.remove_attribute('style')
      img.remove_attribute('width')
      img.remove_attribute('height')
    end
    
    # 링크 URL 절대경로로 변환
    element.css('a').each do |link|
      href = link['href']
      
      # javascript 링크 제거
      if href.blank? || href.start_with?('javascript') || href.include?('logout') || href.include?('login')
        link.replace(link.inner_html)
        next
      end
      
      next if href.start_with?('#')
      
      unless href.start_with?('http')
        if href.start_with?('/')
          link['href'] = "#{base_url.chomp('/')}#{href}"
        else
          link['href'] = "#{base_url.chomp('/')}/#{href}"
        end
      end
      link['target'] = '_blank'
    end
    
    # 불필요한 속성 제거
    element.css('*').each do |node|
      node.remove_attribute('onclick')
      node.remove_attribute('onload')
      node.remove_attribute('onfocus')
      node.remove_attribute('onblur')
    end
    
    # 완전히 빈 div, span 등만 정리 (콘텐츠 보존)
    element.css('div, span').each do |node|
      # 자식 요소가 없고, 텍스트도 없는 경우만 제거
      if node.children.empty? && node.text.strip.empty?
        node.remove
      end
    end
    
    result = element.inner_html.strip
    
    # CSS import 문 제거
    result = result.gsub(/<link[^>]*>/i, '')
    result = result.gsub(/@import[^;]*;/i, '')
    
    result
  end
  
  # 날짜 파싱
  def parse_datetime(text)
    return nil if text.blank?
    
    # "2026-01-22 10:30:00" 형식
    if text =~ /(\d{4})-(\d{2})-(\d{2})\s+(\d{2}):(\d{2})/
      return Time.zone.local($1.to_i, $2.to_i, $3.to_i, $4.to_i, $5.to_i) rescue nil
    end
    
    # "26-01-22 10:30" 형식
    if text =~ /(\d{2})-(\d{2})-(\d{2})\s+(\d{2}):(\d{2})/
      year = $1.to_i + 2000
      return Time.zone.local(year, $2.to_i, $3.to_i, $4.to_i, $5.to_i) rescue nil
    end
    
    # "01-22" 형식
    if text =~ /^(\d{2})-(\d{2})$/
      return Time.zone.local(Time.current.year, $1.to_i, $2.to_i) rescue nil
    end
    
    nil
  end
end
