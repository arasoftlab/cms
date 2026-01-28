class CreateSnmpDevices < ActiveRecord::Migration[8.1]
  def change
    create_table :snmp_devices do |t|
      t.string :name, null: false
      t.string :host, null: false
      t.integer :port, default: 161
      t.string :community, default: 'public'
      t.string :snmp_version, default: '2c'
      t.string :device_type, default: 'unknown'
      t.string :manufacturer
      t.string :model
      t.string :location
      t.text :description
      t.text :sys_descr
      t.string :sys_object_id
      t.string :sys_name
      t.string :sys_contact
      t.string :sys_location
      t.bigint :sys_uptime
      t.boolean :active, default: true
      t.integer :position, default: 0
      t.datetime :last_checked_at
      t.string :last_status
      t.integer :timeout, default: 3
      t.integer :retries, default: 1
      t.text :custom_oids

      t.timestamps
    end

    add_index :snmp_devices, :host, unique: true
    add_index :snmp_devices, :active
    add_index :snmp_devices, :device_type
    add_index :snmp_devices, :position
  end
end
