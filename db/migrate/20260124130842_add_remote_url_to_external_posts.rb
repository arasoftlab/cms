class AddRemoteUrlToExternalPosts < ActiveRecord::Migration[8.1]
  def change
    add_column :external_posts, :remote_url, :string
  end
end
