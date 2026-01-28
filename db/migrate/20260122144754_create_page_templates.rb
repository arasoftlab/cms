class CreatePageTemplates < ActiveRecord::Migration[8.1]
  def change
    create_table :page_templates do |t|
      t.string :name, null: false
      t.string :identifier, null: false
      t.text :description
      t.text :html_structure
      t.string :css_classes
      t.string :thumbnail
      t.boolean :active, default: true
      t.integer :position, default: 0

      t.timestamps
    end
    add_index :page_templates, :identifier, unique: true
    add_index :page_templates, :active
  end
end
