module IntranetHelper
  def render_intranet_menu_item(menu, indent: false)
    return '' unless menu.active?

    # 메뉴 경로 결정
    menu_path = case menu.menu_type
                when 'external_board'
                  menu.external_board.present? ? intranet_external_board_path(menu.external_board) : '#'
                else
                  menu.path.presence || '#'
                end

    # 현재 페이지 확인
    is_active = menu_path != '#' && request.path.start_with?(menu_path.split('?').first)

    # 스타일 설정
    link_style = [
      "display: flex",
      "align-items: center",
      "padding: 10px 16px",
      "border-radius: 10px",
      "color: #e2e8f0",
      "text-decoration: none",
      "transition: all 0.2s",
      "font-size: 14px"
    ]
    
    link_style << "background: #334155" if is_active
    link_style << "padding-left: 36px" if indent

    link_to menu_path, 
            style: link_style.join("; "),
            target: menu.target,
            onmouseover: is_active ? "" : "this.style.background='#1e293b'",
            onmouseout: is_active ? "" : "this.style.background='transparent'" do
      concat(render_menu_icon(menu))
      concat(content_tag(:span, menu.name))
    end
  end

  def render_menu_icon(menu)
    return ''.html_safe if menu.icon.blank?

    icon_svg = menu.icon_svg
    return ''.html_safe if icon_svg.blank?

    content_tag(:svg, icon_svg.html_safe, 
                style: "width: 20px; height: 20px; margin-right: 12px; flex-shrink: 0;", 
                fill: "none", 
                stroke: "currentColor", 
                viewBox: "0 0 24 24")
  end
end
