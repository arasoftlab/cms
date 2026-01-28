class AddRequireLoginToBoards < ActiveRecord::Migration[8.1]
  def change
    add_column :boards, :require_login, :boolean, default: false
  end
end
