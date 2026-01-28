class Admin::ProxmoxServersController < Admin::BaseController
  before_action :set_proxmox_server, only: [:show, :edit, :update, :destroy, :test_connection]

  def index
    @proxmox_servers = ProxmoxServer.ordered
  end

  def show
    @dashboard_data = @proxmox_server.fetch_dashboard_data
  end

  def new
    @proxmox_server = ProxmoxServer.new(port: 8006, realm: 'pam', verify_ssl: false)
  end

  def edit
  end

  def create
    @proxmox_server = ProxmoxServer.new(proxmox_server_params)

    if @proxmox_server.save
      redirect_to admin_proxmox_servers_path, notice: "Proxmox 서버가 등록되었습니다."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @proxmox_server.update(proxmox_server_params)
      redirect_to admin_proxmox_servers_path, notice: "Proxmox 서버 정보가 수정되었습니다."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @proxmox_server.destroy
    redirect_to admin_proxmox_servers_path, notice: "Proxmox 서버가 삭제되었습니다."
  end

  def test_connection
    result = @proxmox_server.test_connection
    if result[:success]
      redirect_to admin_proxmox_servers_path, notice: "연결 성공! Proxmox 버전: #{result[:data]['version']}"
    else
      redirect_to admin_proxmox_servers_path, alert: "연결 실패: #{result[:error]}"
    end
  end

  private

  def set_proxmox_server
    @proxmox_server = ProxmoxServer.find(params[:id])
  end

  def proxmox_server_params
    params.require(:proxmox_server).permit(
      :name, :host, :port, :username, :password, :realm, 
      :verify_ssl, :active, :position, :use_api_token, 
      :api_token_id, :api_token_secret
    )
  end
end
