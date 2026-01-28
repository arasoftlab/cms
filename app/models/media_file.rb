class MediaFile < ApplicationRecord
  has_one_attached :file

  validates :name, presence: true
  validates :file, presence: true

  scope :images, -> { joins(:file_attachment).where(active_storage_attachments: { content_type: %w[image/jpeg image/png image/gif image/webp] }) }
  scope :documents, -> { joins(:file_attachment).where.not(active_storage_attachments: { content_type: %w[image/jpeg image/png image/gif image/webp] }) }
  scope :recent, -> { order(created_at: :desc) }

  def image?
    file.content_type&.start_with?("image/")
  end

  def file_url
    Rails.application.routes.url_helpers.rails_blob_path(file, only_path: true) if file.attached?
  end
end
