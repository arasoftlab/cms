class CreateIntranetMenus < ActiveRecord::Migration[8.1]
  def change
    create_table :intranet_menus do |t|
      t.string :name, null: false
      t.string :path
      t.text :icon
      t.integer :parent_id
      t.integer :position, default: 0
      t.string :menu_type, default: 'link'  # link, divider, header, external_board
      t.string :target, default: '_self'    # _self, _blank
      t.boolean :active, default: true
      t.string :description
      t.integer :external_board_id          # 외부 게시판 연결용

      t.timestamps
    end

    add_index :intranet_menus, :parent_id
    add_index :intranet_menus, :position
    add_index :intranet_menus, :active
    add_index :intranet_menus, :menu_type
    add_index :intranet_menus, :external_board_id
  end
end
