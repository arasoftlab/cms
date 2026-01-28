class Admin::DashboardController < Admin::BaseController
  def index
    @pages_count = Page.count
    @published_pages_count = Page.published.count
    @content_blocks_count = ContentBlock.count
    @menus_count = Menu.count
    @media_files_count = MediaFile.count
    @recent_pages = Page.order(updated_at: :desc).limit(5)
  end
end
