class CreateContentBlocks < ActiveRecord::Migration[8.1]
  def change
    create_table :content_blocks do |t|
      t.string :name
      t.string :identifier
      t.text :content
      t.string :block_type

      t.timestamps
    end
    add_index :content_blocks, :identifier, unique: true
  end
end
