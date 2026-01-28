class CreateMenuItems < ActiveRecord::Migration[8.1]
  def change
    create_table :menu_items do |t|
      t.references :menu, null: false, foreign_key: true
      t.string :title
      t.string :url
      t.string :target
      t.integer :position
      t.integer :parent_id
      t.references :page, null: false, foreign_key: true

      t.timestamps
    end
  end
end
