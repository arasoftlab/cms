class Role < ApplicationRecord
  has_many :user_roles, dependent: :destroy
  has_many :users, through: :user_roles

  validates :name, presence: true, uniqueness: true

  ROLES = %w[admin manager user guest].freeze

  scope :ordered, -> { order(:name) }
end
