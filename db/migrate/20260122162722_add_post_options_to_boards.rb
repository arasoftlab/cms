class AddPostOptionsToBoards < ActiveRecord::Migration[8.1]
  def change
    add_column :boards, :allow_edit, :boolean, default: true
    add_column :boards, :allow_delete, :boolean, default: true
    add_column :boards, :allow_print, :boolean, default: true
  end
end
