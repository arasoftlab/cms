class AddApiEnabledToBoards < ActiveRecord::Migration[8.1]
  def change
    add_column :boards, :api_enabled, :boolean, default: false
  end
end
