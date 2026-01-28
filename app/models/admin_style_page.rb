class AdminStylePage < ApplicationRecord
  belongs_to :admin_style
  
  validates :page_type, presence: true
  validates :page_type, uniqueness: { scope: :admin_style_id }
  
  scope :enabled, -> { where(enabled: true) }
  
  def page_type_name
    AdminStyle::PAGE_TYPES[page_type] || page_type
  end
end
