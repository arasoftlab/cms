class ChangePageIdNullableInMenuItems < ActiveRecord::Migration[8.1]
  def change
    change_column_null :menu_items, :page_id, true
  end
end
