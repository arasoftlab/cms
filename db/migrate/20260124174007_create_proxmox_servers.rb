class CreateProxmoxServers < ActiveRecord::Migration[8.1]
  def change
    create_table :proxmox_servers do |t|
      t.string :name, null: false
      t.string :host, null: false
      t.integer :port, default: 8006
      t.string :username, null: false
      t.string :encrypted_password
      t.string :realm, default: 'pam'
      t.boolean :verify_ssl, default: false
      t.boolean :active, default: true
      t.integer :position, default: 0
      t.string :api_token_id
      t.string :encrypted_api_token_secret
      t.boolean :use_api_token, default: false
      t.datetime :last_checked_at
      t.string :last_status

      t.timestamps
    end

    add_index :proxmox_servers, :active
    add_index :proxmox_servers, :position
  end
end
