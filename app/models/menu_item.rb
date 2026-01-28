class MenuItem < ApplicationRecord
  belongs_to :menu
  belongs_to :page, optional: true
  belongs_to :board, optional: true
  belongs_to :parent, class_name: "MenuItem", optional: true
  has_many :children, class_name: "MenuItem", foreign_key: "parent_id", dependent: :destroy

  validates :title, presence: true

  scope :root_items, -> { where(parent_id: nil).order(position: :asc) }

  def link_url
    if page.present?
      "/#{page.slug}"
    elsif board.present?
      "/board/#{board.identifier}"
    else
      url
    end
  end

  def link_type
    if page.present?
      :page
    elsif board.present?
      :board
    elsif url.present?
      :url
    else
      :none
    end
  end

  # 메뉴 아이템이 표시 가능한지 확인 (메인 사이트용)
  def visible?
    # 게시판 연결인 경우 게시판이 활성화되어 있고 메인 사이트에 노출되어야 함
    if board.present?
      return false unless board.active?
      return false unless board.display_location_main_site? || board.display_location_both?
    end
    # 페이지 연결인 경우 페이지가 게시됨 상태여야 함
    return false if page.present? && !page.published?
    true
  end
end
