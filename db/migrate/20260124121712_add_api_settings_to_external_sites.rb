class AddApiSettingsToExternalSites < ActiveRecord::Migration[8.1]
  def change
    add_column :external_sites, :boards_api_path, :string, default: '/api/boards'
    add_column :external_sites, :posts_api_path, :string, default: '/api/boards/{board_id}/posts'
    add_column :external_sites, :post_api_path, :string, default: '/api/posts/{post_id}'
    add_column :external_sites, :use_api, :boolean, default: true
  end
end
