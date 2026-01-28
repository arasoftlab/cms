class AdminStyle < ApplicationRecord
  has_many :admin_style_pages, dependent: :destroy
  
  validates :name, presence: true
  
  scope :active, -> { where(active: true) }
  
  # 페이지 타입 정의
  PAGE_TYPES = {
    'menus' => '메뉴 관리',
    'boards' => '게시판 관리',
    'posts' => '게시글 관리',
    'pages' => '페이지 관리',
    'users' => '사용자 관리',
    'intranet_pages' => '인트라넷 페이지',
    'external_sites' => '외부 사이트',
    'media_files' => '미디어 파일',
    'content_blocks' => '컨텐츠 블록',
    'settings' => '설정'
  }.freeze
  
  SHADOW_STYLES = {
    'none' => '없음',
    'small' => '작게',
    'medium' => '보통',
    'large' => '크게'
  }.freeze
  
  BORDER_RADIUS_OPTIONS = {
    '0px' => '없음 (0px)',
    '4px' => '작게 (4px)',
    '8px' => '보통 (8px)',
    '12px' => '크게 (12px)',
    '16px' => '매우 크게 (16px)'
  }.freeze
  
  def self.current
    find_by(is_default: true, active: true) || active.first || new
  end
  
  def self.for_page(page_type, page_identifier = nil)
    style = joins(:admin_style_pages)
            .where(admin_style_pages: { page_type: page_type, enabled: true })
            .where(active: true)
            .first
    
    style || current
  end
  
  def self.page_enabled?(page_type, page_identifier = nil)
    style = current
    return false unless style.persisted?
    
    page = style.admin_style_pages.find_by(page_type: page_type)
    page.nil? || page.enabled?
  end
  
  def set_as_default!
    AdminStyle.where.not(id: id).update_all(is_default: false)
    update!(is_default: true)
  end
  
  def shadow_css
    case shadow_style
    when 'none'
      'none'
    when 'small'
      '0 1px 3px rgba(0,0,0,0.1)'
    when 'medium'
      '0 4px 6px rgba(0,0,0,0.1)'
    when 'large'
      '0 10px 25px rgba(0,0,0,0.15)'
    else
      '0 1px 3px rgba(0,0,0,0.1)'
    end
  end
  
  def to_css_variables
    {
      '--primary-color' => primary_color,
      '--secondary-color' => secondary_color,
      '--accent-color' => accent_color,
      '--danger-color' => danger_color,
      '--warning-color' => warning_color,
      '--background-color' => background_color,
      '--card-background' => card_background,
      '--text-color' => text_color,
      '--text-muted-color' => text_muted_color,
      '--border-color' => border_color,
      '--border-radius' => border_radius,
      '--shadow' => shadow_css,
      '--header-gradient-start' => header_gradient_start,
      '--header-gradient-end' => header_gradient_end
    }
  end
  
  def css_variables_string
    to_css_variables.map { |k, v| "#{k}: #{v};" }.join(' ')
  end
  
  def self.create_default!
    return if any?
    
    style = create!(
      name: '기본 스타일',
      description: '시스템 기본 스타일',
      is_default: true,
      active: true
    )
    
    # 모든 페이지에 대해 기본 활성화
    PAGE_TYPES.keys.each do |page_type|
      style.admin_style_pages.create!(page_type: page_type, enabled: true)
    end
    
    style
  end
end
