class RenameLoginEmailToLoginIdInExternalSites < ActiveRecord::Migration[8.1]
  def change
    rename_column :external_sites, :login_email, :login_id
  end
end
