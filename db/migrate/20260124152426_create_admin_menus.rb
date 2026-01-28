class CreateAdminMenus < ActiveRecord::Migration[8.1]
  def change
    create_table :admin_menus do |t|
      t.string :name, null: false
      t.string :path
      t.text :icon
      t.integer :parent_id
      t.integer :position, default: 0
      t.string :menu_type, default: 'link'
      t.string :target, default: '_self'
      t.boolean :active, default: true
      t.string :description

      t.timestamps
    end

    add_index :admin_menus, :parent_id
    add_index :admin_menus, :position
    add_index :admin_menus, :active
  end
end
