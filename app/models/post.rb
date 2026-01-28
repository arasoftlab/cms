class Post < ApplicationRecord
  belongs_to :board
  has_many_attached :attachments

  has_secure_password validations: false

  enum :status, { draft: 0, published: 1, hidden: 2 }

  validates :title, presence: true
  validates :author_name, presence: true
  validates :content, presence: true
  validates :password, presence: true, on: :create, if: :require_password?

  scope :published_posts, -> { where(status: :published) }
  scope :notices, -> { where(is_notice: true) }
  scope :regular, -> { where(is_notice: false) }
  scope :ordered, -> { order(is_notice: :desc, created_at: :desc) }
  scope :recent, -> { order(created_at: :desc) }

  before_save :set_published_at

  def increment_view_count!
    increment!(:view_count)
  end

  def secret?
    is_secret
  end

  def notice?
    is_notice
  end

  # 비밀번호 확인
  def verify_password(input_password)
    return true if password_digest.blank?
    authenticate(input_password)
  end

  private

  def set_published_at
    self.published_at = Time.current if published? && published_at.nil?
  end

  def require_password?
    board&.allow_edit? || board&.allow_delete?
  end
end
