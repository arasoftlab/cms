Rails.application.routes.draw do
  devise_for :users
  devise_for :admins, path: "admin", path_names: {
    sign_in: "login",
    sign_out: "logout",
    sign_up: "register"
  }

  # Admin namespace
  namespace :admin do
    root "dashboard#index"
    resources :pages
    resources :page_templates
    resources :boards do
      member do
        patch :toggle_active
      end
      resources :posts do
        collection do
          get :export
          post :import
          get :download_template
        end
      end
    end
    resources :content_blocks
    resources :menus do
      resources :menu_items, except: [:index, :show] do
        member do
          post :move_up
          post :move_down
        end
      end
    end
    resources :admin_menus, except: [:index, :show] do
      collection do
        post :create_defaults
      end
      member do
        post :move_up
        post :move_down
        post :toggle_active
      end
    end
    resources :media_files do
      collection do
        post :upload_tinymce
        get :library
      end
    end
    resources :intranet_pages do
      member do
        delete :delete_attachment
      end
    end
    resources :intranet_menus do
      collection do
        post :reorder
        post :create_defaults
      end
      member do
        post :move_up
        post :move_down
        post :toggle_active
      end
    end
    resources :users do
      member do
        get :permissions
        patch :permissions
      end
    end
    resources :roles
    
    # 스타일 관리
    resources :proxmox_servers do
      member do
        post :test_connection
      end
    end
    
    resources :ups_devices do
      member do
        post :test_connection
      end
    end
    
    resources :snmp_devices do
      member do
        post :test_connection
        post :refresh
        get :query_oid
      end
      collection do
        get :scan
        post :add_from_scan
      end
    end
    
    resources :admin_styles do
      member do
        post :set_default
        post :toggle_page
      end
      collection do
        post :create_default
      end
    end
    
    # 외부 사이트 연동
    resources :external_sites do
      collection do
        post :test_connection_ajax
        post :test_api_endpoint
        post :test_scraping
        get :display_settings
        patch :update_display_settings
        post :sync_all  # 전체 외부 사이트 동기화
      end
      member do
        post :test_connection
        post :fetch_boards
        post :create_boards_from_tables
        post :add_board
        post :sync_posts  # 특정 사이트 게시글 동기화
      end
      resources :external_boards, only: [:show, :edit, :update, :destroy] do
        member do
          post :sync  # 특정 게시판 동기화
          post :sync
        end
      end
    end
    
    # API 설정
    get "api_settings", to: "api_settings#index", as: :api_settings
    patch "api_settings", to: "api_settings#update"
    post "api_settings/regenerate_token", to: "api_settings#regenerate_token", as: :api_regenerate_token
    delete "api_settings/revoke_token", to: "api_settings#revoke_token", as: :api_revoke_token
  end

  # API 라우트
  namespace :api do
    # 인증
    post "login", to: "auth#login"
    post "logout", to: "auth#logout"
    post "refresh_token", to: "auth#refresh_token"
    
    # 게시판
    get "boards", to: "boards#index"
    get "boards/:identifier", to: "boards#show"
    get "boards/:identifier/posts", to: "boards#posts"
    
    # 게시글
    get "posts/:id", to: "posts#show"
  end

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

  # Frontend routes
  root "pages#home"
  
  # 인트라넷 라우트
  scope "/intranet", as: :intranet do
    get "/", to: "intranet#index", as: :root
    get "/board/:board_id", to: "intranet#board_index", as: :board_posts
    get "/board/:board_id/new", to: "intranet#board_new", as: :new_board_post
    post "/board/:board_id", to: "intranet#board_create", as: :create_board_post
    get "/board/:board_id/export", to: "intranet#board_export", as: :export_board_posts
    post "/board/:board_id/import", to: "intranet#board_import", as: :import_board_posts
    get "/board/:board_id/template", to: "intranet#board_template", as: :template_board_posts
    get "/board/:board_id/:id", to: "intranet#board_show", as: :board_post
    get "/external/:id", to: "intranet#external_board", as: :external_board
    get "/external/:id/post/:post_id", to: "intranet#external_post", as: :external_post
    get "/proxmox", to: "intranet#proxmox", as: :proxmox
    get "/ups", to: "intranet#ups", as: :ups_status
    get "/snmp", to: "intranet#snmp", as: :snmp_status
    get "/:slug", to: "intranet#show", as: :page
  end
  
  # 게시판 라우트
  scope "/board" do
    get "/:board_id", to: "boards#index", as: :board_posts
    get "/:board_id/new", to: "boards#new", as: :new_board_post
    post "/:board_id", to: "boards#create", as: :create_board_post
    get "/:board_id/export", to: "boards#export", as: :export_board_posts
    post "/:board_id/import", to: "boards#import", as: :import_board_posts
    get "/:board_id/template", to: "boards#download_template", as: :template_board_posts
    get "/:board_id/:id", to: "boards#show", as: :board_post
    get "/:board_id/:id/edit", to: "boards#edit", as: :edit_board_post
    patch "/:board_id/:id", to: "boards#update", as: :update_board_post
    delete "/:board_id/:id", to: "boards#destroy", as: :destroy_board_post
    get "/:board_id/:id/print", to: "boards#print", as: :print_board_post
    post "/:board_id/:id/verify", to: "boards#verify_password", as: :verify_board_post
  end
  
  get "/:slug", to: "pages#show", as: :page
end
