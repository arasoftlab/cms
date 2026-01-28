class CreateAdminStyles < ActiveRecord::Migration[8.1]
  def change
    create_table :admin_styles do |t|
      t.string :name, null: false
      t.text :description
      t.string :primary_color, default: '#3b82f6'
      t.string :secondary_color, default: '#6b7280'
      t.string :accent_color, default: '#059669'
      t.string :danger_color, default: '#dc2626'
      t.string :warning_color, default: '#f59e0b'
      t.string :background_color, default: '#f9fafb'
      t.string :card_background, default: '#ffffff'
      t.string :text_color, default: '#1f2937'
      t.string :text_muted_color, default: '#6b7280'
      t.string :border_color, default: '#e5e7eb'
      t.string :border_radius, default: '8px'
      t.string :shadow_style, default: 'small'
      t.string :header_gradient_start, default: '#667eea'
      t.string :header_gradient_end, default: '#764ba2'
      t.boolean :active, default: true
      t.boolean :is_default, default: false

      t.timestamps
    end
    
    add_index :admin_styles, :active
    add_index :admin_styles, :is_default
  end
end
