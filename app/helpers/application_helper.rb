module ApplicationHelper
  def render_admin_menu_item(menu)
    return '' unless menu.active?

    menu_path = menu.path.presence || '#'
    is_active = menu_path != '#' && request.path.start_with?(menu_path.split('?').first)

    link_to menu_path, 
            class: "flex items-center px-4 py-2 rounded hover:bg-gray-800 #{is_active ? 'bg-gray-800' : ''}" do
      if menu.icon.present?
        icon_svg = menu.icon_svg
        concat(content_tag(:svg, icon_svg.html_safe, 
                          class: "w-5 h-5 mr-3", 
                          fill: "none", 
                          stroke: "currentColor", 
                          viewBox: "0 0 24 24"))
      end
      concat(menu.name)
    end
  end

  def render_main_menu_item_row(menu, item, depth = 0)
    row_bg = depth > 0 ? '#fafafa' : 'white'
    
    content_tag(:tr, style: "border-bottom: 1px solid #f3f4f6; transition: background-color 0.15s; background: #{row_bg};",
                onmouseover: "this.style.backgroundColor='#f0f9ff'",
                onmouseout: "this.style.backgroundColor='#{row_bg}'") do
      # 순서 칸
      order_cell = content_tag(:td, style: "padding: 12px 16px; text-align: center;") do
        content_tag(:div, style: "display: flex; align-items: center; justify-content: center; gap: 4px;") do
          up_link = link_to(move_up_admin_menu_menu_item_path(menu, item),
                           data: { turbo_method: :post },
                           style: "display: flex; align-items: center; justify-content: center; width: 24px; height: 24px; color: #9ca3af; border-radius: 4px; transition: all 0.15s;",
                           onmouseover: "this.style.backgroundColor='#e5e7eb'; this.style.color='#374151'",
                           onmouseout: "this.style.backgroundColor='transparent'; this.style.color='#9ca3af'") do
            content_tag(:svg, style: "width: 14px; height: 14px;", fill: "none", stroke: "currentColor", viewBox: "0 0 24 24") do
              tag.path("stroke-linecap": "round", "stroke-linejoin": "round", "stroke-width": "2", d: "M5 15l7-7 7 7")
            end
          end
          
          position_span = content_tag(:span, item.position || 0, style: "font-size: 12px; color: #9ca3af; width: 20px; text-align: center; font-weight: 500;")
          
          down_link = link_to(move_down_admin_menu_menu_item_path(menu, item),
                             data: { turbo_method: :post },
                             style: "display: flex; align-items: center; justify-content: center; width: 24px; height: 24px; color: #9ca3af; border-radius: 4px; transition: all 0.15s;",
                             onmouseover: "this.style.backgroundColor='#e5e7eb'; this.style.color='#374151'",
                             onmouseout: "this.style.backgroundColor='transparent'; this.style.color='#9ca3af'") do
            content_tag(:svg, style: "width: 14px; height: 14px;", fill: "none", stroke: "currentColor", viewBox: "0 0 24 24") do
              tag.path("stroke-linecap": "round", "stroke-linejoin": "round", "stroke-width": "2", d: "M19 9l-7 7-7-7")
            end
          end
          
          up_link + position_span + down_link
        end
      end
      
      # 메뉴명 칸
      name_cell = content_tag(:td, style: "padding: 12px 16px;") do
        content_tag(:div, style: "padding-left: #{depth * 20}px; display: flex; align-items: center;") do
          prefix = depth > 0 ? content_tag(:span, "└ ", style: "color: #d1d5db; margin-right: 6px;") : "".html_safe
          prefix + content_tag(:span, item.title, style: "font-weight: 500; color: #1f2937;")
        end
      end
      
      # 연결 칸
      link_cell = content_tag(:td, style: "padding: 12px 16px;") do
        if item.page.present?
          content_tag(:span, style: "font-size: 13px;") do
            content_tag(:span, "페이지: ", style: "color: #9ca3af;") + 
            content_tag(:span, item.page.title, style: "color: #1f2937;")
          end
        elsif item.board.present?
          content_tag(:span, style: "font-size: 13px;") do
            content_tag(:span, "게시판: ", style: "color: #9ca3af;") + 
            content_tag(:span, item.board.name, style: "color: #1f2937;")
          end
        elsif item.url.present?
          content_tag(:code, truncate(item.url, length: 35), style: "font-size: 12px; background: #f3f4f6; padding: 4px 8px; border-radius: 4px; color: #4b5563;")
        else
          content_tag(:span, "-", style: "color: #d1d5db;")
        end
      end
      
      # 타겟 칸
      target_cell = content_tag(:td, style: "padding: 12px 16px; text-align: center;") do
        if item.target == "_blank"
          content_tag(:span, "새창", style: "display: inline-block; padding: 4px 10px; font-size: 11px; font-weight: 500; border-radius: 20px; background: #fef3c7; color: #b45309;")
        else
          content_tag(:span, "-", style: "color: #d1d5db;")
        end
      end
      
      # 작업 칸
      action_cell = content_tag(:td, style: "padding: 8px 12px; text-align: center; width: 180px; min-width: 180px; white-space: nowrap;") do
        content_tag(:div, style: "display: inline-flex; gap: 4px; align-items: center;") do
          add_child = link_to(new_admin_menu_menu_item_path(menu, parent_id: item.id),
                              style: "display: inline-flex; align-items: center; padding: 5px 8px; font-size: 11px; font-weight: 500; background: #f3f4f6; color: #4b5563; border-radius: 4px; text-decoration: none;",
                              title: "하위 메뉴 추가") do
            raw('<svg style="width: 11px; height: 11px; margin-right: 3px;" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4v16m8-8H4" /></svg>') + "하위"
          end
          
          edit_link = link_to(edit_admin_menu_menu_item_path(menu, item),
                              style: "display: inline-flex; align-items: center; padding: 5px 8px; font-size: 11px; font-weight: 500; background: #dbeafe; color: #1d4ed8; border-radius: 4px; text-decoration: none;") do
            raw('<svg style="width: 11px; height: 11px; margin-right: 3px;" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z" /></svg>') + "수정"
          end
          
          delete_link = link_to(admin_menu_menu_item_path(menu, item),
                                data: { turbo_method: :delete, turbo_confirm: "삭제하시겠습니까?" },
                                style: "display: inline-flex; align-items: center; padding: 5px 8px; font-size: 11px; font-weight: 500; background: #fee2e2; color: #dc2626; border-radius: 4px; text-decoration: none;") do
            raw('<svg style="width: 11px; height: 11px; margin-right: 3px;" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16" /></svg>') + "삭제"
          end
          
          add_child + edit_link + delete_link
        end
      end
      
      order_cell + name_cell + link_cell + target_cell + action_cell
    end
  end
end
