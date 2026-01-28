class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # API 토큰 자동 생성
  has_secure_token :api_token

  has_many :user_roles, dependent: :destroy
  has_many :roles, through: :user_roles
  has_many :board_permissions, dependent: :destroy
  has_many :page_permissions, dependent: :destroy
  has_one :intranet_permission, dependent: :destroy

  validates :name, presence: true

  scope :active, -> { where(active: true) }
  scope :ordered, -> { order(name: :asc) }

  def display_name
    name.presence || email
  end

  def has_role?(role_name)
    roles.exists?(name: role_name)
  end

  def admin?
    has_role?('admin')
  end

  # 게시판 권한 체크
  def can_view_board?(board)
    return true unless board.require_login?
    permission = board_permissions.find_by(board: board)
    permission&.can_view? || has_role?('admin')
  end

  def can_write_board?(board)
    return board.allow_user_post? unless board.require_login?
    permission = board_permissions.find_by(board: board)
    (permission&.can_write? && board.allow_user_post?) || has_role?('admin')
  end

  def can_edit_board?(board)
    return board.allow_edit? unless board.require_login?
    permission = board_permissions.find_by(board: board)
    (permission&.can_edit? && board.allow_edit?) || has_role?('admin')
  end

  def can_delete_board?(board)
    return board.allow_delete? unless board.require_login?
    permission = board_permissions.find_by(board: board)
    (permission&.can_delete? && board.allow_delete?) || has_role?('admin')
  end

  def can_print_board?(board)
    return board.allow_print? unless board.require_login?
    permission = board_permissions.find_by(board: board)
    (permission&.can_print? && board.allow_print?) || has_role?('admin')
  end

  def can_excel_download_board?(board)
    return board.allow_excel_download? unless board.require_login?
    permission = board_permissions.find_by(board: board)
    (permission&.can_excel_download? && board.allow_excel_download?) || has_role?('admin')
  end

  def can_excel_upload_board?(board)
    return board.allow_excel_upload? unless board.require_login?
    permission = board_permissions.find_by(board: board)
    (permission&.can_excel_upload? && board.allow_excel_upload?) || has_role?('admin')
  end

  # 인트라넷 접근 권한
  def can_access_intranet?
    intranet_permission&.can_access? || has_role?('admin')
  end

  # 페이지 접근 권한
  def can_view_page?(page)
    return true unless page.require_login?
    permission = page_permissions.find_by(page: page)
    permission&.can_view? || has_role?('admin')
  end
end
