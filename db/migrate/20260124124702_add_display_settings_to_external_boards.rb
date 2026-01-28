class AddDisplaySettingsToExternalBoards < ActiveRecord::Migration[8.1]
  def change
    add_column :external_boards, :display_enabled, :boolean, default: false
    add_column :external_boards, :display_order, :integer, default: 0
    add_column :external_boards, :display_location, :string, default: 'intranet'
    add_column :external_boards, :max_posts, :integer, default: 10
    add_column :external_boards, :custom_title, :string
    add_column :external_boards, :show_on_dashboard, :boolean, default: false
  end
end
