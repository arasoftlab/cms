class PageTemplate < ApplicationRecord
  has_many :pages, dependent: :nullify

  validates :name, presence: true
  validates :identifier, presence: true, uniqueness: true

  scope :active, -> { where(active: true) }
  scope :ordered, -> { order(position: :asc, name: :asc) }

  # 템플릿에서 사용할 수 있는 플레이스홀더 목록
  PLACEHOLDERS = {
    "{{title}}" => "페이지 제목",
    "{{content}}" => "페이지 내용",
    "{{featured_image}}" => "대표 이미지",
    "{{meta_title}}" => "메타 제목",
    "{{meta_description}}" => "메타 설명",
    "{{published_at}}" => "발행일"
  }.freeze

  # 페이지 데이터를 템플릿에 적용
  def render_with(page, view_context)
    return page.content if html_structure.blank?

    html = html_structure.dup
    html.gsub!("{{title}}", ERB::Util.html_escape(page.title))
    html.gsub!("{{content}}", page.content.to_s)
    html.gsub!("{{meta_title}}", ERB::Util.html_escape(page.meta_title.to_s))
    html.gsub!("{{meta_description}}", ERB::Util.html_escape(page.meta_description.to_s))
    html.gsub!("{{published_at}}", page.published_at&.strftime("%Y년 %m월 %d일") || "")
    
    if page.featured_image.attached?
      html.gsub!("{{featured_image}}", view_context.image_tag(page.featured_image, class: "w-full h-auto"))
    else
      html.gsub!("{{featured_image}}", "")
    end

    html
  end
end
