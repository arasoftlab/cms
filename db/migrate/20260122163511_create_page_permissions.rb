class CreatePagePermissions < ActiveRecord::Migration[8.1]
  def change
    create_table :page_permissions do |t|
      t.references :user, null: false, foreign_key: true
      t.references :page, null: false, foreign_key: true
      t.boolean :can_view, default: true

      t.timestamps
    end
    
    add_index :page_permissions, [:user_id, :page_id], unique: true
  end
end
