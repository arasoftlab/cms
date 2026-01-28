class Admin < ApplicationRecord
  ROLES = %w[super_admin admin editor].freeze

  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  validates :name, presence: true
  validates :role, inclusion: { in: ROLES }, allow_nil: true

  before_create :set_default_role

  def super_admin?
    role == "super_admin"
  end

  def admin?
    role.in?(%w[super_admin admin])
  end

  def editor?
    role.in?(%w[super_admin admin editor])
  end

  private

  def set_default_role
    self.role ||= "editor"
  end
end
