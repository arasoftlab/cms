class CreateExternalBoards < ActiveRecord::Migration[8.1]
  def change
    create_table :external_boards do |t|
      t.references :external_site, null: false, foreign_key: true
      t.integer :remote_id
      t.string :name, null: false
      t.string :identifier, null: false
      t.text :description
      t.string :board_type
      t.boolean :active, default: true
      t.boolean :sync_enabled, default: true
      t.integer :sync_interval, default: 60
      t.datetime :last_synced_at
      t.integer :cached_post_count, default: 0

      t.timestamps
    end
    
    add_index :external_boards, [:external_site_id, :identifier], unique: true
  end
end
