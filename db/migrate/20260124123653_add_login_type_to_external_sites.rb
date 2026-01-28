class AddLoginTypeToExternalSites < ActiveRecord::Migration[8.1]
  def change
    add_column :external_sites, :login_type, :string, default: 'json_api'
    add_column :external_sites, :login_form_fields, :text
    add_column :external_sites, :login_id_field, :string, default: 'mb_id'
    add_column :external_sites, :login_password_field, :string, default: 'mb_password'
    add_column :external_sites, :login_success_indicator, :string
  end
end
