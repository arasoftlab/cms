class AddScrapingSettingsToExternalSites < ActiveRecord::Migration[8.1]
  def change
    add_column :external_sites, :data_fetch_type, :string, default: 'api'
    add_column :external_sites, :board_list_path, :string, default: '/bbs/board.php?bo_table={board_id}'
    add_column :external_sites, :board_list_selector, :string
    add_column :external_sites, :post_list_selector, :string, default: '.bo_tit a'
    add_column :external_sites, :post_title_selector, :string, default: '.bo_tit a'
    add_column :external_sites, :post_link_selector, :string, default: '.bo_tit a'
    add_column :external_sites, :post_date_selector, :string, default: '.td_datetime'
    add_column :external_sites, :post_author_selector, :string, default: '.sv_member'
    add_column :external_sites, :post_content_selector, :string, default: '#bo_v_con'
    add_column :external_sites, :post_id_pattern, :string, default: 'wr_id=(\d+)'
    add_column :external_sites, :gnuboard_tables, :text
  end
end
