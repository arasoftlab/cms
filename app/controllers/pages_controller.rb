class PagesController < ApplicationController
  def home
    @page = Page.friendly.find("home") rescue nil
    @content_blocks = ContentBlock.all.index_by(&:identifier)
    @main_menu = Menu.find_by_identifier("main_menu")
  end

  def show
    @page = Page.friendly.find(params[:slug])
    
    unless @page.published?
      raise ActiveRecord::RecordNotFound unless admin_signed_in?
    end

    @content_blocks = ContentBlock.all.index_by(&:identifier)
    @main_menu = Menu.find_by_identifier("main_menu")
  rescue ActiveRecord::RecordNotFound
    render file: Rails.root.join("public", "404.html"), status: :not_found, layout: false
  end
end
