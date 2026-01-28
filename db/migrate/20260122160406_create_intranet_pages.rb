class CreateIntranetPages < ActiveRecord::Migration[8.1]
  def change
    create_table :intranet_pages do |t|
      t.string :title, null: false
      t.string :slug, null: false
      t.text :content
      t.integer :status, default: 0, null: false
      t.datetime :published_at
      t.integer :position, default: 0
      t.string :meta_title
      t.text :meta_description
      t.string :icon
      t.boolean :show_in_sidebar, default: true

      t.timestamps
    end
    add_index :intranet_pages, :slug, unique: true
    add_index :intranet_pages, :status
    add_index :intranet_pages, :position
  end
end
