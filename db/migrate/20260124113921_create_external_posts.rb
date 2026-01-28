class CreateExternalPosts < ActiveRecord::Migration[8.1]
  def change
    create_table :external_posts do |t|
      t.references :external_board, null: false, foreign_key: true
      t.integer :remote_id, null: false
      t.string :title
      t.text :content
      t.string :author_name
      t.string :category
      t.integer :view_count, default: 0
      t.datetime :remote_created_at
      t.datetime :remote_updated_at

      t.timestamps
    end
    
    add_index :external_posts, [:external_board_id, :remote_id], unique: true
  end
end
