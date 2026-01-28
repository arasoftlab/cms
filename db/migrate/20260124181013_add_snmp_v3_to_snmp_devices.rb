class AddSnmpV3ToSnmpDevices < ActiveRecord::Migration[8.1]
  def change
    add_column :snmp_devices, :security_level, :string, default: 'noAuthNoPriv'
    add_column :snmp_devices, :auth_protocol, :string, default: 'md5'
    add_column :snmp_devices, :encrypted_auth_password, :string
    add_column :snmp_devices, :priv_protocol, :string, default: 'des'
    add_column :snmp_devices, :encrypted_priv_password, :string
    add_column :snmp_devices, :security_name, :string
    add_column :snmp_devices, :context_name, :string
  end
end
