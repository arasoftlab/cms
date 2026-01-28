module AdminStyleHelper
  def admin_style
    @admin_style ||= AdminStyle.current rescue nil
  end
  
  def styled?(page_type = nil)
    return false unless admin_style&.persisted?
    return true if page_type.nil?
    
    AdminStyle.page_enabled?(page_type)
  end
  
  def style_var(name, default = nil)
    return default unless admin_style&.persisted?
    
    case name
    when :primary then admin_style.primary_color
    when :secondary then admin_style.secondary_color
    when :accent then admin_style.accent_color
    when :danger then admin_style.danger_color
    when :warning then admin_style.warning_color
    when :background then admin_style.background_color
    when :card_background then admin_style.card_background
    when :text then admin_style.text_color
    when :text_muted then admin_style.text_muted_color
    when :border then admin_style.border_color
    when :border_radius then admin_style.border_radius
    when :shadow then admin_style.shadow_css
    when :header_gradient_start then admin_style.header_gradient_start
    when :header_gradient_end then admin_style.header_gradient_end
    else default
    end
  end
  
  def header_gradient
    return 'linear-gradient(135deg, #667eea 0%, #764ba2 100%)' unless admin_style&.persisted?
    "linear-gradient(135deg, #{admin_style.header_gradient_start} 0%, #{admin_style.header_gradient_end} 100%)"
  end
  
  def card_style
    return {} unless admin_style&.persisted?
    {
      background: admin_style.card_background,
      'border-radius': admin_style.border_radius,
      'box-shadow': admin_style.shadow_css
    }
  end
  
  def button_primary_style
    return {} unless admin_style&.persisted?
    {
      background: "linear-gradient(135deg, #{admin_style.primary_color} 0%, #{darken_color(admin_style.primary_color, 10)} 100%)",
      color: 'white',
      'border-radius': admin_style.border_radius
    }
  end
  
  private
  
  def darken_color(hex, percent)
    hex = hex.gsub('#', '')
    r = [0, hex[0..1].to_i(16) - (255 * percent / 100)].max
    g = [0, hex[2..3].to_i(16) - (255 * percent / 100)].max
    b = [0, hex[4..5].to_i(16) - (255 * percent / 100)].max
    "#%02x%02x%02x" % [r, g, b]
  end
end
