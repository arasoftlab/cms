class Board < ApplicationRecord
  has_many :posts, dependent: :destroy

  enum :board_type, { general: 0, gallery: 1, faq: 2, qna: 3 }
  enum :display_location, { main_site: 0, intranet: 1, both: 2 }, prefix: true
  
  validates :name, presence: true
  validates :identifier, presence: true, uniqueness: true, 
            format: { with: /\A[a-z0-9_]+\z/, message: "영문 소문자, 숫자, 언더스코어만 사용 가능합니다" }

  scope :active, -> { where(active: true) }
  scope :ordered, -> { order(position: :asc, name: :asc) }
  scope :for_main_site, -> { where(display_location: [:main_site, :both]) }
  scope :for_intranet, -> { where(display_location: [:intranet, :both]) }

  def to_param
    identifier
  end
end
