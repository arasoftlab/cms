class CreatePosts < ActiveRecord::Migration[8.1]
  def change
    create_table :posts do |t|
      t.references :board, null: false, foreign_key: true
      t.string :title, null: false
      t.text :content
      t.string :author_name
      t.string :author_email
      t.string :password_digest
      t.string :category
      t.integer :view_count, default: 0
      t.boolean :is_notice, default: false
      t.boolean :is_secret, default: false
      t.integer :status, default: 0
      t.datetime :published_at

      t.timestamps
    end
    add_index :posts, [:board_id, :is_notice]
    add_index :posts, [:board_id, :status]
    add_index :posts, :published_at
  end
end
