# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_01_24_181013) do
  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "admin_menus", force: :cascade do |t|
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.string "description"
    t.text "icon"
    t.string "menu_type", default: "link"
    t.string "name", null: false
    t.integer "parent_id"
    t.string "path"
    t.integer "position", default: 0
    t.string "target", default: "_self"
    t.datetime "updated_at", null: false
    t.index ["active"], name: "index_admin_menus_on_active"
    t.index ["parent_id"], name: "index_admin_menus_on_parent_id"
    t.index ["position"], name: "index_admin_menus_on_position"
  end

  create_table "admin_style_pages", force: :cascade do |t|
    t.integer "admin_style_id", null: false
    t.datetime "created_at", null: false
    t.boolean "enabled", default: true
    t.string "page_identifier"
    t.string "page_type", null: false
    t.datetime "updated_at", null: false
    t.index ["admin_style_id"], name: "index_admin_style_pages_on_admin_style_id"
    t.index ["enabled"], name: "index_admin_style_pages_on_enabled"
    t.index ["page_type", "page_identifier"], name: "index_admin_style_pages_on_page_type_and_page_identifier"
  end

  create_table "admin_styles", force: :cascade do |t|
    t.string "accent_color", default: "#059669"
    t.boolean "active", default: true
    t.string "background_color", default: "#f9fafb"
    t.string "border_color", default: "#e5e7eb"
    t.string "border_radius", default: "8px"
    t.string "card_background", default: "#ffffff"
    t.datetime "created_at", null: false
    t.string "danger_color", default: "#dc2626"
    t.text "description"
    t.string "header_gradient_end", default: "#764ba2"
    t.string "header_gradient_start", default: "#667eea"
    t.boolean "is_default", default: false
    t.string "name", null: false
    t.string "primary_color", default: "#3b82f6"
    t.string "secondary_color", default: "#6b7280"
    t.string "shadow_style", default: "small"
    t.string "text_color", default: "#1f2937"
    t.string "text_muted_color", default: "#6b7280"
    t.datetime "updated_at", null: false
    t.string "warning_color", default: "#f59e0b"
    t.index ["active"], name: "index_admin_styles_on_active"
    t.index ["is_default"], name: "index_admin_styles_on_is_default"
  end

  create_table "admins", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "name"
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.string "role"
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_admins_on_email", unique: true
    t.index ["reset_password_token"], name: "index_admins_on_reset_password_token", unique: true
  end

  create_table "api_settings", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "description"
    t.string "key"
    t.datetime "updated_at", null: false
    t.text "value"
  end

  create_table "board_permissions", force: :cascade do |t|
    t.integer "board_id", null: false
    t.boolean "can_delete", default: true
    t.boolean "can_edit", default: true
    t.boolean "can_excel_download", default: false
    t.boolean "can_excel_upload", default: false
    t.boolean "can_print", default: true
    t.boolean "can_view", default: true
    t.boolean "can_write", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["board_id"], name: "index_board_permissions_on_board_id"
    t.index ["user_id", "board_id"], name: "index_board_permissions_on_user_id_and_board_id", unique: true
    t.index ["user_id"], name: "index_board_permissions_on_user_id"
  end

  create_table "boards", force: :cascade do |t|
    t.boolean "active", default: true
    t.boolean "allow_attachments", default: true
    t.boolean "allow_comments", default: true
    t.boolean "allow_delete", default: true
    t.boolean "allow_edit", default: true
    t.boolean "allow_excel_download", default: false
    t.boolean "allow_excel_upload", default: false
    t.boolean "allow_print", default: true
    t.boolean "allow_user_post", default: true
    t.boolean "api_enabled", default: false
    t.integer "board_type", default: 0
    t.datetime "created_at", null: false
    t.text "description"
    t.integer "display_location", default: 0, null: false
    t.string "identifier", null: false
    t.integer "max_attachments", default: 5
    t.string "name", null: false
    t.integer "position", default: 0
    t.integer "posts_per_page", default: 20
    t.boolean "require_login", default: false
    t.datetime "updated_at", null: false
    t.boolean "use_category", default: false
    t.index ["active"], name: "index_boards_on_active"
    t.index ["identifier"], name: "index_boards_on_identifier", unique: true
  end

  create_table "content_blocks", force: :cascade do |t|
    t.string "block_type"
    t.text "content"
    t.datetime "created_at", null: false
    t.string "identifier"
    t.string "name"
    t.datetime "updated_at", null: false
    t.index ["identifier"], name: "index_content_blocks_on_identifier", unique: true
  end

  create_table "external_boards", force: :cascade do |t|
    t.boolean "active", default: true
    t.string "board_type"
    t.integer "cached_post_count", default: 0
    t.datetime "created_at", null: false
    t.string "custom_title"
    t.text "description"
    t.boolean "display_enabled", default: false
    t.string "display_location", default: "intranet"
    t.integer "display_order", default: 0
    t.integer "external_site_id", null: false
    t.string "identifier", null: false
    t.datetime "last_synced_at"
    t.integer "max_posts", default: 10
    t.string "name", null: false
    t.integer "remote_id"
    t.boolean "show_on_dashboard", default: false
    t.boolean "sync_enabled", default: true
    t.integer "sync_interval", default: 60
    t.datetime "updated_at", null: false
    t.index ["external_site_id", "identifier"], name: "index_external_boards_on_external_site_id_and_identifier", unique: true
    t.index ["external_site_id"], name: "index_external_boards_on_external_site_id"
  end

  create_table "external_posts", force: :cascade do |t|
    t.string "author_name"
    t.string "category"
    t.text "content"
    t.datetime "created_at", null: false
    t.integer "external_board_id", null: false
    t.datetime "remote_created_at"
    t.integer "remote_id", null: false
    t.datetime "remote_updated_at"
    t.string "remote_url"
    t.string "title"
    t.datetime "updated_at", null: false
    t.integer "view_count", default: 0
    t.index ["external_board_id", "remote_id"], name: "index_external_posts_on_external_board_id_and_remote_id", unique: true
    t.index ["external_board_id"], name: "index_external_posts_on_external_board_id"
  end

  create_table "external_sites", force: :cascade do |t|
    t.boolean "active", default: true
    t.text "api_token"
    t.string "api_url", null: false
    t.string "board_list_path", default: "/bbs/board.php?bo_table={board_id}"
    t.string "board_list_selector"
    t.string "boards_api_path", default: "/api/boards"
    t.datetime "created_at", null: false
    t.string "data_fetch_type", default: "api"
    t.text "description"
    t.text "gnuboard_tables"
    t.datetime "last_connected_at"
    t.string "last_error"
    t.string "login_api_path"
    t.text "login_form_fields"
    t.string "login_id"
    t.string "login_id_field", default: "mb_id"
    t.string "login_password_encrypted"
    t.string "login_password_field", default: "mb_password"
    t.string "login_success_indicator"
    t.string "login_type", default: "json_api"
    t.string "name", null: false
    t.string "post_api_path", default: "/api/posts/{post_id}"
    t.string "post_author_selector", default: ".sv_member"
    t.string "post_content_selector", default: "#bo_v_con"
    t.string "post_date_selector", default: ".td_datetime"
    t.string "post_id_pattern", default: "wr_id=(\\d+)"
    t.string "post_link_selector", default: ".bo_tit a"
    t.string "post_list_selector", default: ".bo_tit a"
    t.string "post_title_selector", default: ".bo_tit a"
    t.string "posts_api_path", default: "/api/boards/{board_id}/posts"
    t.datetime "token_expires_at"
    t.datetime "updated_at", null: false
    t.string "url", null: false
    t.boolean "use_api", default: true
  end

  create_table "intranet_menus", force: :cascade do |t|
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.string "description"
    t.integer "external_board_id"
    t.text "icon"
    t.string "menu_type", default: "link"
    t.string "name", null: false
    t.integer "parent_id"
    t.string "path"
    t.integer "position", default: 0
    t.string "target", default: "_self"
    t.datetime "updated_at", null: false
    t.index ["active"], name: "index_intranet_menus_on_active"
    t.index ["external_board_id"], name: "index_intranet_menus_on_external_board_id"
    t.index ["menu_type"], name: "index_intranet_menus_on_menu_type"
    t.index ["parent_id"], name: "index_intranet_menus_on_parent_id"
    t.index ["position"], name: "index_intranet_menus_on_position"
  end

  create_table "intranet_pages", force: :cascade do |t|
    t.text "content"
    t.datetime "created_at", null: false
    t.string "icon"
    t.text "meta_description"
    t.string "meta_title"
    t.integer "position", default: 0
    t.datetime "published_at"
    t.boolean "show_in_sidebar", default: true
    t.string "slug", null: false
    t.integer "status", default: 0, null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["position"], name: "index_intranet_pages_on_position"
    t.index ["slug"], name: "index_intranet_pages_on_slug", unique: true
    t.index ["status"], name: "index_intranet_pages_on_status"
  end

  create_table "intranet_permissions", force: :cascade do |t|
    t.boolean "can_access", default: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["user_id"], name: "index_intranet_permissions_on_user_id", unique: true
  end

  create_table "media_files", force: :cascade do |t|
    t.string "alt_text"
    t.datetime "created_at", null: false
    t.string "name"
    t.datetime "updated_at", null: false
  end

  create_table "menu_items", force: :cascade do |t|
    t.integer "board_id"
    t.datetime "created_at", null: false
    t.integer "menu_id", null: false
    t.integer "page_id"
    t.integer "parent_id"
    t.integer "position"
    t.string "target"
    t.string "title"
    t.datetime "updated_at", null: false
    t.string "url"
    t.index ["board_id"], name: "index_menu_items_on_board_id"
    t.index ["menu_id"], name: "index_menu_items_on_menu_id"
    t.index ["page_id"], name: "index_menu_items_on_page_id"
  end

  create_table "menus", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "identifier"
    t.string "name"
    t.datetime "updated_at", null: false
    t.index ["identifier"], name: "index_menus_on_identifier", unique: true
  end

  create_table "page_permissions", force: :cascade do |t|
    t.boolean "can_view", default: true
    t.datetime "created_at", null: false
    t.integer "page_id", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["page_id"], name: "index_page_permissions_on_page_id"
    t.index ["user_id", "page_id"], name: "index_page_permissions_on_user_id_and_page_id", unique: true
    t.index ["user_id"], name: "index_page_permissions_on_user_id"
  end

  create_table "page_templates", force: :cascade do |t|
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.string "css_classes"
    t.text "description"
    t.text "html_structure"
    t.string "identifier", null: false
    t.string "name", null: false
    t.integer "position", default: 0
    t.string "thumbnail"
    t.datetime "updated_at", null: false
    t.index ["active"], name: "index_page_templates_on_active"
    t.index ["identifier"], name: "index_page_templates_on_identifier", unique: true
  end

  create_table "pages", force: :cascade do |t|
    t.text "content"
    t.datetime "created_at", null: false
    t.text "meta_description"
    t.string "meta_title"
    t.integer "page_template_id"
    t.integer "position"
    t.datetime "published_at"
    t.boolean "require_login", default: false
    t.string "slug"
    t.integer "status"
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["page_template_id"], name: "index_pages_on_page_template_id"
    t.index ["slug"], name: "index_pages_on_slug", unique: true
  end

  create_table "posts", force: :cascade do |t|
    t.string "author_email"
    t.string "author_name"
    t.integer "board_id", null: false
    t.string "category"
    t.text "content"
    t.datetime "created_at", null: false
    t.boolean "is_notice", default: false
    t.boolean "is_secret", default: false
    t.string "password_digest"
    t.datetime "published_at"
    t.integer "status", default: 0
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.integer "view_count", default: 0
    t.index ["board_id", "is_notice"], name: "index_posts_on_board_id_and_is_notice"
    t.index ["board_id", "status"], name: "index_posts_on_board_id_and_status"
    t.index ["board_id"], name: "index_posts_on_board_id"
    t.index ["published_at"], name: "index_posts_on_published_at"
  end

  create_table "proxmox_servers", force: :cascade do |t|
    t.boolean "active", default: true
    t.string "api_token_id"
    t.datetime "created_at", null: false
    t.string "encrypted_api_token_secret"
    t.string "encrypted_password"
    t.string "host", null: false
    t.datetime "last_checked_at"
    t.string "last_status"
    t.string "name", null: false
    t.integer "port", default: 8006
    t.integer "position", default: 0
    t.string "realm", default: "pam"
    t.datetime "updated_at", null: false
    t.boolean "use_api_token", default: false
    t.string "username", null: false
    t.boolean "verify_ssl", default: false
    t.index ["active"], name: "index_proxmox_servers_on_active"
    t.index ["position"], name: "index_proxmox_servers_on_position"
  end

  create_table "roles", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "description"
    t.string "name"
    t.datetime "updated_at", null: false
  end

  create_table "snmp_devices", force: :cascade do |t|
    t.boolean "active", default: true
    t.string "auth_protocol", default: "md5"
    t.string "community", default: "public"
    t.string "context_name"
    t.datetime "created_at", null: false
    t.text "custom_oids"
    t.text "description"
    t.string "device_type", default: "unknown"
    t.string "encrypted_auth_password"
    t.string "encrypted_priv_password"
    t.string "host", null: false
    t.datetime "last_checked_at"
    t.string "last_status"
    t.string "location"
    t.string "manufacturer"
    t.string "model"
    t.string "name", null: false
    t.integer "port", default: 161
    t.integer "position", default: 0
    t.string "priv_protocol", default: "des"
    t.integer "retries", default: 1
    t.string "security_level", default: "noAuthNoPriv"
    t.string "security_name"
    t.string "snmp_version", default: "2c"
    t.string "sys_contact"
    t.text "sys_descr"
    t.string "sys_location"
    t.string "sys_name"
    t.string "sys_object_id"
    t.bigint "sys_uptime"
    t.integer "timeout", default: 3
    t.datetime "updated_at", null: false
    t.index ["active"], name: "index_snmp_devices_on_active"
    t.index ["device_type"], name: "index_snmp_devices_on_device_type"
    t.index ["host"], name: "index_snmp_devices_on_host", unique: true
    t.index ["position"], name: "index_snmp_devices_on_position"
  end

  create_table "ups_devices", force: :cascade do |t|
    t.boolean "active", default: true
    t.string "community", default: "public"
    t.datetime "created_at", null: false
    t.text "description"
    t.string "host", null: false
    t.datetime "last_checked_at"
    t.string "last_status"
    t.string "location"
    t.string "manufacturer", default: "Delta"
    t.string "model"
    t.string "name", null: false
    t.integer "port", default: 161
    t.integer "position", default: 0
    t.integer "retries", default: 1
    t.string "snmp_version", default: "2c"
    t.integer "timeout", default: 5
    t.datetime "updated_at", null: false
    t.index ["active"], name: "index_ups_devices_on_active"
    t.index ["position"], name: "index_ups_devices_on_position"
  end

  create_table "user_roles", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "role_id", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["role_id"], name: "index_user_roles_on_role_id"
    t.index ["user_id"], name: "index_user_roles_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.boolean "active", default: true
    t.string "api_token"
    t.datetime "created_at", null: false
    t.string "department"
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "name"
    t.string "phone"
    t.string "position"
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.datetime "updated_at", null: false
    t.index ["api_token"], name: "index_users_on_api_token", unique: true
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "admin_style_pages", "admin_styles"
  add_foreign_key "board_permissions", "boards"
  add_foreign_key "board_permissions", "users"
  add_foreign_key "external_boards", "external_sites"
  add_foreign_key "external_posts", "external_boards"
  add_foreign_key "intranet_permissions", "users"
  add_foreign_key "menu_items", "boards"
  add_foreign_key "menu_items", "menus"
  add_foreign_key "menu_items", "pages"
  add_foreign_key "page_permissions", "pages"
  add_foreign_key "page_permissions", "users"
  add_foreign_key "pages", "page_templates"
  add_foreign_key "posts", "boards"
  add_foreign_key "user_roles", "roles"
  add_foreign_key "user_roles", "users"
end
