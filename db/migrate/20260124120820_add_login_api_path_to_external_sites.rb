class AddLoginApiPathToExternalSites < ActiveRecord::Migration[8.1]
  def change
    add_column :external_sites, :login_api_path, :string
  end
end
