class AddRequireLoginToPages < ActiveRecord::Migration[8.1]
  def change
    add_column :pages, :require_login, :boolean, default: false
  end
end
