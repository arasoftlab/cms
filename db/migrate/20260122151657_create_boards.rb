class CreateBoards < ActiveRecord::Migration[8.1]
  def change
    create_table :boards do |t|
      t.string :name, null: false
      t.string :identifier, null: false
      t.text :description
      t.integer :board_type, default: 0
      t.integer :posts_per_page, default: 20
      t.boolean :allow_comments, default: true
      t.boolean :use_category, default: false
      t.boolean :active, default: true
      t.integer :position, default: 0

      t.timestamps
    end
    add_index :boards, :identifier, unique: true
    add_index :boards, :active
  end
end
