class ContentBlock < ApplicationRecord
  BLOCK_TYPES = %w[text html hero banner footer sidebar header].freeze

  validates :name, presence: true
  validates :identifier, presence: true, uniqueness: true
  validates :block_type, inclusion: { in: BLOCK_TYPES }

  scope :by_type, ->(type) { where(block_type: type) }

  def self.find_by_identifier(identifier)
    find_by(identifier: identifier)
  end
end
