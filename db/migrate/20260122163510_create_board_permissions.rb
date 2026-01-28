class CreateBoardPermissions < ActiveRecord::Migration[8.1]
  def change
    create_table :board_permissions do |t|
      t.references :user, null: false, foreign_key: true
      t.references :board, null: false, foreign_key: true
      t.boolean :can_view, default: true
      t.boolean :can_write, default: true
      t.boolean :can_edit, default: true
      t.boolean :can_delete, default: true
      t.boolean :can_print, default: true
      t.boolean :can_excel_download, default: false
      t.boolean :can_excel_upload, default: false

      t.timestamps
    end
    
    add_index :board_permissions, [:user_id, :board_id], unique: true
  end
end
