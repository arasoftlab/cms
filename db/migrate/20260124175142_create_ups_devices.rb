class CreateUpsDevices < ActiveRecord::Migration[8.1]
  def change
    create_table :ups_devices do |t|
      t.string :name, null: false
      t.string :host, null: false
      t.integer :port, default: 161
      t.string :community, default: 'public'
      t.string :snmp_version, default: '2c'
      t.boolean :active, default: true
      t.integer :position, default: 0
      t.datetime :last_checked_at
      t.string :last_status
      t.string :manufacturer, default: 'Delta'
      t.string :model
      t.string :location
      t.text :description
      t.integer :timeout, default: 5
      t.integer :retries, default: 1

      t.timestamps
    end

    add_index :ups_devices, :active
    add_index :ups_devices, :position
  end
end
