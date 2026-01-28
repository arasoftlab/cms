class AddDisplayLocationToBoards < ActiveRecord::Migration[8.1]
  def change
    add_column :boards, :display_location, :integer, default: 0, null: false
  end
end
