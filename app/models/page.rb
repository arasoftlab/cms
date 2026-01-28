class Page < ApplicationRecord
  extend FriendlyId
  friendly_id :title, use: :slugged

  belongs_to :page_template, optional: true
  has_one_attached :featured_image
  has_many :menu_items, dependent: :nullify

  enum :status, { draft: 0, published: 1, archived: 2 }

  validates :title, presence: true
  validates :slug, presence: true, uniqueness: true

  scope :published_pages, -> { where(status: :published).where("published_at <= ?", Time.current) }
  scope :ordered, -> { order(position: :asc, created_at: :desc) }

  before_save :set_published_at

  private

  def set_published_at
    self.published_at = Time.current if published? && published_at.nil?
  end
end
