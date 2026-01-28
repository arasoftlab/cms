class Menu < ApplicationRecord
  has_many :menu_items, -> { order(position: :asc) }, dependent: :destroy

  validates :name, presence: true
  validates :identifier, presence: true, uniqueness: true

  def self.find_by_identifier(identifier)
    includes(menu_items: :page).find_by(identifier: identifier)
  end
end
