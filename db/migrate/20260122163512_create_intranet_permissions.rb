class CreateIntranetPermissions < ActiveRecord::Migration[8.1]
  def change
    create_table :intranet_permissions do |t|
      t.references :user, null: false, foreign_key: true, index: { unique: true }
      t.boolean :can_access, default: false

      t.timestamps
    end
  end
end
