class Admin::UpsDevicesController < Admin::BaseController
  before_action :set_ups_device, only: [:show, :edit, :update, :destroy, :test_connection]

  def index
    @ups_devices = UpsDevice.ordered
  end

  def show
    @dashboard_data = @ups_device.fetch_dashboard_data
  end

  def new
    @ups_device = UpsDevice.new(port: 161, community: 'public', snmp_version: '2c', manufacturer: 'Delta')
  end

  def edit
  end

  def create
    @ups_device = UpsDevice.new(ups_device_params)

    if @ups_device.save
      redirect_to admin_ups_devices_path, notice: "UPS 장치가 등록되었습니다."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @ups_device.update(ups_device_params)
      redirect_to admin_ups_devices_path, notice: "UPS 장치 정보가 수정되었습니다."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @ups_device.destroy
    redirect_to admin_ups_devices_path, notice: "UPS 장치가 삭제되었습니다."
  end

  def test_connection
    result = @ups_device.test_connection
    if result[:success]
      msg = "연결 성공!"
      msg += " 제조사: #{@ups_device.manufacturer}" if @ups_device.manufacturer.present?
      msg += ", 모델: #{@ups_device.model}" if @ups_device.model.present?
      redirect_to admin_ups_devices_path, notice: msg
    else
      redirect_to admin_ups_devices_path, alert: "연결 실패: #{result[:error]}"
    end
  end

  private

  def set_ups_device
    @ups_device = UpsDevice.find(params[:id])
  end

  def ups_device_params
    params.require(:ups_device).permit(
      :name, :host, :port, :community, :snmp_version,
      :active, :position, :manufacturer, :model, :location,
      :description, :timeout, :retries
    )
  end
end
