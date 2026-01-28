class CreateApiSettings < ActiveRecord::Migration[8.1]
  def change
    create_table :api_settings do |t|
      t.string :key
      t.text :value
      t.string :description

      t.timestamps
    end
  end
end
