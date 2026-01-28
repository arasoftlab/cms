class IntranetPage < ApplicationRecord
  extend FriendlyId
  friendly_id :title, use: :slugged

  has_many_attached :attachments

  enum :status, { draft: 0, published: 1, archived: 2 }

  validates :title, presence: true
  validates :slug, presence: true, uniqueness: true

  scope :published_pages, -> { where(status: :published) }
  scope :sidebar_pages, -> { where(show_in_sidebar: true) }
  scope :ordered, -> { order(position: :asc, title: :asc) }

  def should_generate_new_friendly_id?
    slug.blank? || title_changed?
  end
end
