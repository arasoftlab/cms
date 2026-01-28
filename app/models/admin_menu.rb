class AdminMenu < ApplicationRecord
  belongs_to :parent, class_name: 'AdminMenu', optional: true
  has_many :children, class_name: 'AdminMenu', foreign_key: 'parent_id', dependent: :destroy

  validates :name, presence: true
  validates :menu_type, inclusion: { in: %w[link divider header] }
  validates :position, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  scope :active, -> { where(active: true) }
  scope :root_menus, -> { where(parent_id: nil) }
  scope :ordered, -> { order(position: :asc, id: :asc) }

  MENU_TYPES = {
    'link' => '일반 링크',
    'divider' => '구분선',
    'header' => '헤더 (그룹명)'
  }.freeze

  # 기본 아이콘 SVG (관리자용)
  DEFAULT_ICONS = {
    'dashboard' => '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3 12l2-2m0 0l7-7 7 7M5 10v10a1 1 0 001 1h3m10-11l2 2m-2-2v10a1 1 0 01-1 1h-3m-6 0a1 1 0 001-1v-4a1 1 0 011-1h2a1 1 0 011 1v4a1 1 0 001 1m-6 0h6" />',
    'page' => '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />',
    'template' => '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 5a1 1 0 011-1h14a1 1 0 011 1v2a1 1 0 01-1 1H5a1 1 0 01-1-1V5zM4 13a1 1 0 011-1h6a1 1 0 011 1v6a1 1 0 01-1 1H5a1 1 0 01-1-1v-6zM16 13a1 1 0 011-1h2a1 1 0 011 1v6a1 1 0 01-1 1h-2a1 1 0 01-1-1v-6z" />',
    'board' => '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 11H5m14 0a2 2 0 012 2v6a2 2 0 01-2 2H5a2 2 0 01-2-2v-6a2 2 0 012-2m14 0V9a2 2 0 00-2-2M5 11V9a2 2 0 012-2m0 0V5a2 2 0 012-2h6a2 2 0 012 2v2M7 7h10" />',
    'block' => '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 5a1 1 0 011-1h14a1 1 0 011 1v2a1 1 0 01-1 1H5a1 1 0 01-1-1V5zM4 13a1 1 0 011-1h6a1 1 0 011 1v6a1 1 0 01-1 1H5a1 1 0 01-1-1v-6zM16 13a1 1 0 011-1h2a1 1 0 011 1v6a1 1 0 01-1 1h-2a1 1 0 01-1-1v-6z" />',
    'menu' => '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 6h16M4 12h16M4 18h16" />',
    'media' => '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z" />',
    'intranet' => '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 21V5a2 2 0 00-2-2H7a2 2 0 00-2 2v16m14 0h2m-2 0h-5m-9 0H3m2 0h5M9 7h1m-1 4h1m4-4h1m-1 4h1m-5 10v-5a1 1 0 011-1h2a1 1 0 011 1v5m-4 0h4" />',
    'external' => '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10 6H6a2 2 0 00-2 2v10a2 2 0 002 2h10a2 2 0 002-2v-4M14 4h6m0 0v6m0-6L10 14" />',
    'users' => '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4.354a4 4 0 110 5.292M15 21H3v-1a6 6 0 0112 0v1zm0 0h6v-1a6 6 0 00-9-5.197M13 7a4 4 0 11-8 0 4 4 0 018 0z" />',
    'roles' => '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m5.618-4.016A11.955 11.955 0 0112 2.944a11.955 11.955 0 01-8.618 3.04A12.02 12.02 0 003 9c0 5.591 3.824 10.29 9 11.622 5.176-1.332 9-6.03 9-11.622 0-1.042-.133-2.052-.382-3.016z" />',
    'settings' => '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10.325 4.317c.426-1.756 2.924-1.756 3.35 0a1.724 1.724 0 002.573 1.066c1.543-.94 3.31.826 2.37 2.37a1.724 1.724 0 001.065 2.572c1.756.426 1.756 2.924 0 3.35a1.724 1.724 0 00-1.066 2.573c.94 1.543-.826 3.31-2.37 2.37a1.724 1.724 0 00-2.572 1.065c-.426 1.756-2.924 1.756-3.35 0a1.724 1.724 0 00-2.573-1.066c-1.543.94-3.31-.826-2.37-2.37a1.724 1.724 0 00-1.065-2.572c-1.756-.426-1.756-2.924 0-3.35a1.724 1.724 0 001.066-2.573c-.94-1.543.826-3.31 2.37-2.37.996.608 2.296.07 2.572-1.065z" /><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z" />',
    'palette' => '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 21a4 4 0 01-4-4V5a2 2 0 012-2h4a2 2 0 012 2v12a4 4 0 01-4 4zm0 0h12a2 2 0 002-2v-4a2 2 0 00-2-2h-2.343M11 7.343l1.657-1.657a2 2 0 012.828 0l2.829 2.829a2 2 0 010 2.828l-8.486 8.485M7 17h.01" />'
  }.freeze

  def icon_svg
    return '' if icon.blank?
    DEFAULT_ICONS[icon] || icon
  end

  def display_name_with_depth
    depth = ancestors_count
    "#{'　' * depth}#{'└ ' if depth > 0}#{name}"
  end

  def ancestors_count
    count = 0
    current = self
    while current.parent.present?
      count += 1
      current = current.parent
    end
    count
  end

  class << self
    def nested_tree(parent_id = nil)
      where(parent_id: parent_id).ordered.flat_map do |menu|
        [menu] + nested_tree(menu.id)
      end
    end

    def active_tree
      root_menus.active.ordered.includes(:children)
    end

    def create_default_menus!
      return if any?

      transaction do
        # 대시보드
        create!(name: '대시보드', path: '/admin', icon: 'dashboard', position: 0)
        
        # 콘텐츠 관리
        content = create!(name: '콘텐츠 관리', menu_type: 'header', position: 1)
        create!(name: '페이지', path: '/admin/pages', icon: 'page', parent: content, position: 0)
        create!(name: '페이지 템플릿', path: '/admin/page_templates', icon: 'template', parent: content, position: 1)
        create!(name: '게시판', path: '/admin/boards', icon: 'board', parent: content, position: 2)
        create!(name: '컨텐츠 블록', path: '/admin/content_blocks', icon: 'block', parent: content, position: 3)
        create!(name: '메뉴 관리', path: '/admin/menus', icon: 'menu', parent: content, position: 4)
        create!(name: '미디어 파일', path: '/admin/media_files', icon: 'media', parent: content, position: 5)
        
        # 인트라넷
        intranet = create!(name: '인트라넷', menu_type: 'header', position: 2)
        create!(name: '인트라넷 페이지', path: '/admin/intranet_pages', icon: 'intranet', parent: intranet, position: 0)
        create!(name: '외부 사이트 연동', path: '/admin/external_sites', icon: 'external', parent: intranet, position: 1)
        
        # 사용자 관리
        users = create!(name: '사용자 관리', menu_type: 'header', position: 3)
        create!(name: '사용자', path: '/admin/users', icon: 'users', parent: users, position: 0)
        create!(name: '역할', path: '/admin/roles', icon: 'roles', parent: users, position: 1)
        
        # 설정
        create!(name: '설정', path: '/admin/settings', icon: 'settings', position: 4)
      end
    end
  end
end
