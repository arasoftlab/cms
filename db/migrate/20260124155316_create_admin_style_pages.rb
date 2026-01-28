class CreateAdminStylePages < ActiveRecord::Migration[8.1]
  def change
    create_table :admin_style_pages do |t|
      t.references :admin_style, null: false, foreign_key: true
      t.string :page_type, null: false
      t.string :page_identifier
      t.boolean :enabled, default: true

      t.timestamps
    end
    
    add_index :admin_style_pages, [:page_type, :page_identifier]
    add_index :admin_style_pages, :enabled
  end
end
