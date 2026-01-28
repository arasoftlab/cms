class CreateMediaFiles < ActiveRecord::Migration[8.1]
  def change
    create_table :media_files do |t|
      t.string :name
      t.string :alt_text

      t.timestamps
    end
  end
end
