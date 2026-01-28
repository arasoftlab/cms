class CreateExternalSites < ActiveRecord::Migration[8.1]
  def change
    create_table :external_sites do |t|
      t.string :name, null: false
      t.string :url, null: false
      t.string :api_url, null: false
      t.string :login_email
      t.string :login_password_encrypted
      t.text :api_token
      t.datetime :token_expires_at
      t.boolean :active, default: true
      t.text :description
      t.string :last_error
      t.datetime :last_connected_at

      t.timestamps
    end
  end
end
