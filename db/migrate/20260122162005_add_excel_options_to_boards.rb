class AddExcelOptionsToBoards < ActiveRecord::Migration[8.1]
  def change
    add_column :boards, :allow_excel_download, :boolean, default: false
    add_column :boards, :allow_excel_upload, :boolean, default: false
    add_column :boards, :allow_user_post, :boolean, default: true
    add_column :boards, :allow_attachments, :boolean, default: true
    add_column :boards, :max_attachments, :integer, default: 5
  end
end
