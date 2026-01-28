class IntranetMenu < ApplicationRecord
  # 관계 설정
  belongs_to :parent, class_name: 'IntranetMenu', optional: true
  has_many :children, class_name: 'IntranetMenu', foreign_key: 'parent_id', dependent: :destroy
  belongs_to :external_board, optional: true

  # 유효성 검사
  validates :name, presence: true
  validates :menu_type, inclusion: { in: %w[link divider header external_board] }
  validates :target, inclusion: { in: %w[_self _blank] }
  validates :position, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  # 스코프
  scope :active, -> { where(active: true) }
  scope :root_menus, -> { where(parent_id: nil) }
  scope :ordered, -> { order(position: :asc, id: :asc) }

  # 메뉴 타입
  MENU_TYPES = {
    'link' => '일반 링크',
    'divider' => '구분선',
    'header' => '헤더 (그룹명)',
    'external_board' => '외부 게시판'
  }.freeze

  # 타겟
  TARGETS = {
    '_self' => '현재 창',
    '_blank' => '새 창'
  }.freeze

  # 기본 아이콘 SVG
  DEFAULT_ICONS = {
    'home' => '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3 12l2-2m0 0l7-7 7 7M5 10v10a1 1 0 001 1h3m10-11l2 2m-2-2v10a1 1 0 01-1 1h-3m-6 0a1 1 0 001-1v-4a1 1 0 011-1h2a1 1 0 011 1v4a1 1 0 001 1m-6 0h6" />',
    'document' => '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />',
    'folder' => '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3 7v10a2 2 0 002 2h14a2 2 0 002-2V9a2 2 0 00-2-2h-6l-2-2H5a2 2 0 00-2 2z" />',
    'users' => '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4.354a4 4 0 110 5.292M15 21H3v-1a6 6 0 0112 0v1zm0 0h6v-1a6 6 0 00-9-5.197M13 7a4 4 0 11-8 0 4 4 0 018 0z" />',
    'cog' => '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10.325 4.317c.426-1.756 2.924-1.756 3.35 0a1.724 1.724 0 002.573 1.066c1.543-.94 3.31.826 2.37 2.37a1.724 1.724 0 001.065 2.572c1.756.426 1.756 2.924 0 3.35a1.724 1.724 0 00-1.066 2.573c.94 1.543-.826 3.31-2.37 2.37a1.724 1.724 0 00-2.572 1.065c-.426 1.756-2.924 1.756-3.35 0a1.724 1.724 0 00-2.573-1.066c-1.543.94-3.31-.826-2.37-2.37a1.724 1.724 0 00-1.065-2.572c-1.756-.426-1.756-2.924 0-3.35a1.724 1.724 0 001.066-2.573c-.94-1.543.826-3.31 2.37-2.37.996.608 2.296.07 2.572-1.065z" /><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z" />',
    'calendar' => '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 7V3m8 4V3m-9 8h10M5 21h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v12a2 2 0 002 2z" />',
    'mail' => '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3 8l7.89 5.26a2 2 0 002.22 0L21 8M5 19h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v10a2 2 0 002 2z" />',
    'chart' => '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 19v-6a2 2 0 00-2-2H5a2 2 0 00-2 2v6a2 2 0 002 2h2a2 2 0 002-2zm0 0V9a2 2 0 012-2h2a2 2 0 012 2v10m-6 0a2 2 0 002 2h2a2 2 0 002-2m0 0V5a2 2 0 012-2h2a2 2 0 012 2v14a2 2 0 01-2 2h-2a2 2 0 01-2-2z" />',
    'link' => '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10 6H6a2 2 0 00-2 2v10a2 2 0 002 2h10a2 2 0 002-2v-4M14 4h6m0 0v6m0-6L10 14" />',
    'clipboard' => '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2" />'
  }.freeze

  # 실제 경로 반환
  def resolved_path
    case menu_type
    when 'external_board'
      external_board.present? ? "/intranet/external/#{external_board.id}" : '#'
    when 'divider', 'header'
      '#'
    else
      path.presence || '#'
    end
  end

  # 아이콘 SVG 반환
  def icon_svg
    return '' if icon.blank?
    
    # 미리 정의된 아이콘 키인 경우
    if DEFAULT_ICONS.key?(icon)
      DEFAULT_ICONS[icon]
    else
      # 직접 입력한 SVG path
      icon
    end
  end

  # 계층 구조 표시용 이름
  def display_name_with_depth
    depth = ancestors_count
    "#{'　' * depth}#{'└ ' if depth > 0}#{name}"
  end

  # 조상 수
  def ancestors_count
    count = 0
    current = self
    while current.parent.present?
      count += 1
      current = current.parent
    end
    count
  end

  # 자식 메뉴 포함 전체 삭제
  def destroy_with_children
    children.each(&:destroy_with_children)
    destroy
  end

  # 순서 변경
  def move_to(new_position)
    return if position == new_position
    
    siblings = IntranetMenu.where(parent_id: parent_id).where.not(id: id).ordered
    
    transaction do
      if new_position < position
        # 위로 이동
        siblings.where('position >= ? AND position < ?', new_position, position)
                .update_all('position = position + 1')
      else
        # 아래로 이동
        siblings.where('position > ? AND position <= ?', position, new_position)
                .update_all('position = position - 1')
      end
      update!(position: new_position)
    end
  end

  # 클래스 메서드
  class << self
    # 계층 구조로 정렬된 메뉴 목록
    def nested_tree(parent_id = nil)
      where(parent_id: parent_id).ordered.flat_map do |menu|
        [menu] + nested_tree(menu.id)
      end
    end

    # 활성화된 루트 메뉴와 자식들
    def active_tree
      root_menus.active.ordered.includes(:children, :external_board)
    end

    # 기본 메뉴 생성 (초기 설정용)
    def create_default_menus!
      return if any?

      transaction do
        # 홈
        create!(name: '홈', path: '/intranet', icon: 'home', position: 0)
        
        # 게시판 헤더
        board_header = create!(name: '게시판', menu_type: 'header', position: 1)
        
        # 내부 게시판들
        Board.where(location: 'intranet').order(:position).each_with_index do |board, idx|
          create!(
            name: board.title,
            path: "/intranet/boards/#{board.id}",
            icon: 'document',
            parent: board_header,
            position: idx
          )
        end

        # 외부 게시판 헤더
        if ExternalBoard.display_enabled.for_location('intranet').any?
          ext_header = create!(name: '외부 사이트', menu_type: 'header', position: 2)
          
          ExternalBoard.display_enabled.for_location('intranet').display_ordered.each_with_index do |ext_board, idx|
            create!(
              name: ext_board.display_title,
              menu_type: 'external_board',
              external_board: ext_board,
              icon: 'link',
              parent: ext_header,
              position: idx
            )
          end
        end
      end
    end
  end
end
