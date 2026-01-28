class Admin::SnmpDevicesController < Admin::BaseController
  before_action :set_snmp_device, only: [:show, :edit, :update, :destroy, :test_connection, :refresh]

  def index
    @snmp_devices = SnmpDevice.ordered
    @device_type = params[:type]
    @snmp_devices = @snmp_devices.by_type(@device_type) if @device_type.present?
  end

  def show
    @system_info = @snmp_device.fetch_system_info
    @interfaces = @snmp_device.fetch_interfaces
    @storage = @snmp_device.fetch_storage
    @processors = @snmp_device.fetch_processors
  end

  def new
    @snmp_device = SnmpDevice.new(port: 161, community: 'public', snmp_version: '2c', device_type: 'unknown')
  end

  def edit
  end

  def create
    @snmp_device = SnmpDevice.new(snmp_device_params)

    if @snmp_device.save
      redirect_to admin_snmp_devices_path, notice: "SNMP 장비가 등록되었습니다."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @snmp_device.update(snmp_device_params)
      redirect_to admin_snmp_devices_path, notice: "SNMP 장비 정보가 수정되었습니다."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @snmp_device.destroy
    redirect_to admin_snmp_devices_path, notice: "SNMP 장비가 삭제되었습니다."
  end

  def test_connection
    result = @snmp_device.test_connection
    if result[:success]
      redirect_to admin_snmp_device_path(@snmp_device), notice: "연결 성공! 장비 정보가 업데이트되었습니다."
    else
      redirect_to admin_snmp_devices_path, alert: "연결 실패: #{result[:error]}"
    end
  end

  def refresh
    @snmp_device.test_connection
    redirect_to admin_snmp_device_path(@snmp_device), notice: "장비 정보가 새로고침되었습니다."
  end

  # 네트워크 스캔
  def scan
    @network = params[:network]
    @community = params[:community] || 'public'
    @found_devices = []

    if @network.present?
      begin
        @found_devices = SnmpDevice.scan_network(@network, {
          community: @community,
          timeout: 1,
          snmp_version: params[:snmp_version] || '2c'
        })
        flash.now[:notice] = "#{@found_devices.count}개 장비를 발견했습니다." if @found_devices.any?
        flash.now[:alert] = "발견된 장비가 없습니다." if @found_devices.empty?
      rescue IPAddr::InvalidAddressError
        flash.now[:alert] = "잘못된 네트워크 주소입니다. 예: 192.168.1.0/24"
      rescue => e
        flash.now[:alert] = "스캔 오류: #{e.message}"
      end
    end
  end

  # 스캔 결과에서 장비 추가
  def add_from_scan
    host = params[:host]
    sys_name = params[:sys_name]
    community = params[:community] || 'public'

    if SnmpDevice.exists?(host: host)
      redirect_to scan_admin_snmp_devices_path, alert: "이미 등록된 장비입니다: #{host}"
      return
    end

    device = SnmpDevice.new(
      name: sys_name.presence || host,
      host: host,
      community: community,
      snmp_version: params[:snmp_version] || '2c'
    )

    if device.save
      device.test_connection # 상세 정보 조회
      redirect_to admin_snmp_device_path(device), notice: "장비가 추가되었습니다: #{device.name}"
    else
      redirect_to scan_admin_snmp_devices_path, alert: "장비 추가 실패: #{device.errors.full_messages.join(', ')}"
    end
  end

  # OID 조회
  def query_oid
    @snmp_device = SnmpDevice.find(params[:id])
    @oid = params[:oid]
    @result = nil

    if @oid.present?
      if params[:walk] == '1'
        @result = @snmp_device.send(:snmp_walk, @oid)
      else
        @result = @snmp_device.fetch_oid(@oid)
      end
    end

    render :query_oid
  end

  private

  def set_snmp_device
    @snmp_device = SnmpDevice.find(params[:id])
  end

  def snmp_device_params
    params.require(:snmp_device).permit(
      :name, :host, :port, :community, :snmp_version, :device_type,
      :manufacturer, :model, :location, :description, :active, :position,
      :timeout, :retries,
      # SNMP v3 parameters
      :security_name, :security_level, :context_name,
      :auth_protocol, :auth_password, :priv_protocol, :priv_password
    )
  end
end
