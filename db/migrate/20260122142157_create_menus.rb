class CreateMenus < ActiveRecord::Migration[8.1]
  def change
    create_table :menus do |t|
      t.string :name
      t.string :identifier

      t.timestamps
    end
    add_index :menus, :identifier, unique: true
  end
end
