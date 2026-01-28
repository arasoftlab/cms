class UpsDevice < ApplicationRecord
  # 유효성 검사
  validates :name, presence: true
  validates :host, presence: true
  validates :port, numericality: { only_integer: true, greater_than: 0 }
  validates :snmp_version, inclusion: { in: %w[1 2c 3] }

  # 스코프
  scope :active, -> { where(active: true) }
  scope :ordered, -> { order(position: :asc, name: :asc) }

  # UPS-MIB OIDs (RFC 1628)
  OIDS = {
    # 기본 정보
    manufacturer: '1.3.6.1.2.1.33.1.1.1.0',      # upsIdentManufacturer
    model: '1.3.6.1.2.1.33.1.1.2.0',             # upsIdentModel
    software_version: '1.3.6.1.2.1.33.1.1.3.0',  # upsIdentUPSSoftwareVersion
    agent_version: '1.3.6.1.2.1.33.1.1.4.0',     # upsIdentAgentSoftwareVersion
    name: '1.3.6.1.2.1.33.1.1.5.0',              # upsIdentName
    attached_devices: '1.3.6.1.2.1.33.1.1.6.0',  # upsIdentAttachedDevices

    # 배터리 정보
    battery_status: '1.3.6.1.2.1.33.1.2.1.0',          # upsBatteryStatus
    seconds_on_battery: '1.3.6.1.2.1.33.1.2.2.0',      # upsSecondsOnBattery
    estimated_minutes_remaining: '1.3.6.1.2.1.33.1.2.3.0', # upsEstimatedMinutesRemaining
    estimated_charge_remaining: '1.3.6.1.2.1.33.1.2.4.0',  # upsEstimatedChargeRemaining
    battery_voltage: '1.3.6.1.2.1.33.1.2.5.0',         # upsBatteryVoltage
    battery_current: '1.3.6.1.2.1.33.1.2.6.0',         # upsBatteryCurrent
    battery_temperature: '1.3.6.1.2.1.33.1.2.7.0',     # upsBatteryTemperature

    # 입력 정보
    input_line_bads: '1.3.6.1.2.1.33.1.3.1.0',    # upsInputLineBads
    input_num_lines: '1.3.6.1.2.1.33.1.3.2.0',    # upsInputNumLines
    input_frequency: '1.3.6.1.2.1.33.1.3.3.1.2.1', # upsInputFrequency
    input_voltage: '1.3.6.1.2.1.33.1.3.3.1.3.1',  # upsInputVoltage
    input_current: '1.3.6.1.2.1.33.1.3.3.1.4.1',  # upsInputCurrent
    input_true_power: '1.3.6.1.2.1.33.1.3.3.1.5.1', # upsInputTruePower

    # 출력 정보
    output_source: '1.3.6.1.2.1.33.1.4.1.0',      # upsOutputSource
    output_frequency: '1.3.6.1.2.1.33.1.4.2.0',   # upsOutputFrequency
    output_num_lines: '1.3.6.1.2.1.33.1.4.3.0',   # upsOutputNumLines
    output_voltage: '1.3.6.1.2.1.33.1.4.4.1.2.1', # upsOutputVoltage
    output_current: '1.3.6.1.2.1.33.1.4.4.1.3.1', # upsOutputCurrent
    output_power: '1.3.6.1.2.1.33.1.4.4.1.4.1',   # upsOutputPower
    output_percent_load: '1.3.6.1.2.1.33.1.4.4.1.5.1', # upsOutputPercentLoad

    # 알람 정보
    alarms_present: '1.3.6.1.2.1.33.1.6.1.0',     # upsAlarmsPresent

    # 테스트 정보
    test_results_summary: '1.3.6.1.2.1.33.1.7.3.0', # upsTestResultsSummary
    test_results_detail: '1.3.6.1.2.1.33.1.7.4.0',  # upsTestResultsDetail
    test_start_time: '1.3.6.1.2.1.33.1.7.5.0'       # upsTestStartTime
  }.freeze

  # 배터리 상태 코드
  BATTERY_STATUS = {
    1 => { name: '알 수 없음', color: 'gray' },
    2 => { name: '정상', color: 'green' },
    3 => { name: '배터리 부족', color: 'yellow' },
    4 => { name: '배터리 소진', color: 'red' }
  }.freeze

  # 출력 소스 코드
  OUTPUT_SOURCE = {
    1 => { name: '기타', color: 'gray' },
    2 => { name: '없음', color: 'red' },
    3 => { name: '정상 (상용전원)', color: 'green' },
    4 => { name: '바이패스', color: 'yellow' },
    5 => { name: '배터리', color: 'orange' },
    6 => { name: '부스터', color: 'blue' },
    7 => { name: '감압기', color: 'blue' }
  }.freeze

  # 연결 테스트
  def test_connection
    result = fetch_snmp_data([OIDS[:manufacturer], OIDS[:model]])
    if result[:success]
      update(
        last_checked_at: Time.current, 
        last_status: 'connected',
        manufacturer: result[:data][OIDS[:manufacturer]] || manufacturer,
        model: result[:data][OIDS[:model]] || model
      )
      result
    else
      update(last_checked_at: Time.current, last_status: 'error')
      result
    end
  end

  # 기본 정보 가져오기
  def fetch_identity
    oids = [
      OIDS[:manufacturer], OIDS[:model], OIDS[:software_version],
      OIDS[:agent_version], OIDS[:name], OIDS[:attached_devices]
    ]
    fetch_snmp_data(oids)
  end

  # 배터리 정보 가져오기
  def fetch_battery_status
    oids = [
      OIDS[:battery_status], OIDS[:seconds_on_battery],
      OIDS[:estimated_minutes_remaining], OIDS[:estimated_charge_remaining],
      OIDS[:battery_voltage], OIDS[:battery_current], OIDS[:battery_temperature]
    ]
    result = fetch_snmp_data(oids)
    return result unless result[:success]

    data = result[:data]
    {
      success: true,
      data: {
        status: data[OIDS[:battery_status]]&.to_i,
        status_text: BATTERY_STATUS[data[OIDS[:battery_status]]&.to_i]&.dig(:name) || '알 수 없음',
        status_color: BATTERY_STATUS[data[OIDS[:battery_status]]&.to_i]&.dig(:color) || 'gray',
        seconds_on_battery: data[OIDS[:seconds_on_battery]]&.to_i,
        estimated_minutes_remaining: data[OIDS[:estimated_minutes_remaining]]&.to_i,
        estimated_charge_remaining: data[OIDS[:estimated_charge_remaining]]&.to_i,
        voltage: data[OIDS[:battery_voltage]]&.to_f / 10.0, # 0.1V 단위
        current: data[OIDS[:battery_current]]&.to_f / 10.0, # 0.1A 단위
        temperature: data[OIDS[:battery_temperature]]&.to_i
      }
    }
  end

  # 입력 정보 가져오기
  def fetch_input_status
    oids = [
      OIDS[:input_line_bads], OIDS[:input_num_lines],
      OIDS[:input_frequency], OIDS[:input_voltage],
      OIDS[:input_current], OIDS[:input_true_power]
    ]
    result = fetch_snmp_data(oids)
    return result unless result[:success]

    data = result[:data]
    {
      success: true,
      data: {
        line_bads: data[OIDS[:input_line_bads]]&.to_i,
        num_lines: data[OIDS[:input_num_lines]]&.to_i,
        frequency: data[OIDS[:input_frequency]]&.to_f / 10.0, # 0.1Hz 단위
        voltage: data[OIDS[:input_voltage]]&.to_i,
        current: data[OIDS[:input_current]]&.to_f / 10.0, # 0.1A 단위
        true_power: data[OIDS[:input_true_power]]&.to_i
      }
    }
  end

  # 출력 정보 가져오기
  def fetch_output_status
    oids = [
      OIDS[:output_source], OIDS[:output_frequency], OIDS[:output_num_lines],
      OIDS[:output_voltage], OIDS[:output_current],
      OIDS[:output_power], OIDS[:output_percent_load]
    ]
    result = fetch_snmp_data(oids)
    return result unless result[:success]

    data = result[:data]
    source_code = data[OIDS[:output_source]]&.to_i
    {
      success: true,
      data: {
        source: source_code,
        source_text: OUTPUT_SOURCE[source_code]&.dig(:name) || '알 수 없음',
        source_color: OUTPUT_SOURCE[source_code]&.dig(:color) || 'gray',
        frequency: data[OIDS[:output_frequency]]&.to_f / 10.0, # 0.1Hz 단위
        num_lines: data[OIDS[:output_num_lines]]&.to_i,
        voltage: data[OIDS[:output_voltage]]&.to_i,
        current: data[OIDS[:output_current]]&.to_f / 10.0, # 0.1A 단위
        power: data[OIDS[:output_power]]&.to_i,
        percent_load: data[OIDS[:output_percent_load]]&.to_i
      }
    }
  end

  # 알람 정보 가져오기
  def fetch_alarms
    result = fetch_snmp_data([OIDS[:alarms_present]])
    return result unless result[:success]

    {
      success: true,
      data: {
        alarms_present: result[:data][OIDS[:alarms_present]]&.to_i || 0
      }
    }
  end

  # 전체 대시보드 데이터 가져오기
  def fetch_dashboard_data
    identity = fetch_identity
    battery = fetch_battery_status
    input = fetch_input_status
    output = fetch_output_status
    alarms = fetch_alarms

    {
      identity: identity,
      battery: battery,
      input: input,
      output: output,
      alarms: alarms,
      overall_status: determine_overall_status(battery, output, alarms)
    }
  end

  private

  def fetch_snmp_data(oids)
    require 'snmp'

    manager_opts = {
      host: host,
      port: port,
      community: community,
      timeout: timeout || 5,
      retries: retries || 1
    }

    # SNMP 버전 설정
    case snmp_version
    when '1'
      manager_opts[:version] = :SNMPv1
    when '2c'
      manager_opts[:version] = :SNMPv2c
    end

    data = {}
    SNMP::Manager.open(manager_opts) do |manager|
      oids.each do |oid|
        begin
          response = manager.get([oid])
          response.each_varbind do |vb|
            # NoSuchObject, NoSuchInstance 등의 예외 처리
            unless vb.value.is_a?(SNMP::NoSuchObject) || vb.value.is_a?(SNMP::NoSuchInstance)
              data[oid] = vb.value.to_s
            end
          end
        rescue => e
          Rails.logger.warn "SNMP OID #{oid} 조회 실패: #{e.message}"
        end
      end
    end

    { success: true, data: data }
  rescue SNMP::RequestTimeout
    { success: false, error: "연결 시간 초과 (#{host}:#{port})" }
  rescue => e
    { success: false, error: e.message }
  end

  def determine_overall_status(battery, output, alarms)
    return { status: 'error', text: '연결 오류', color: 'gray' } unless battery[:success] && output[:success]

    # 알람이 있으면 경고
    if alarms[:success] && alarms[:data][:alarms_present] > 0
      return { status: 'warning', text: '알람 발생', color: 'red' }
    end

    # 배터리 모드면 경고
    if output[:data][:source] == 5
      return { status: 'battery', text: '배터리 운전 중', color: 'orange' }
    end

    # 배터리 상태 확인
    if battery[:data][:status] == 4
      return { status: 'critical', text: '배터리 소진', color: 'red' }
    elsif battery[:data][:status] == 3
      return { status: 'warning', text: '배터리 부족', color: 'yellow' }
    end

    # 출력 소스 확인
    if output[:data][:source] == 3
      return { status: 'normal', text: '정상 운전', color: 'green' }
    elsif output[:data][:source] == 4
      return { status: 'bypass', text: '바이패스', color: 'yellow' }
    end

    { status: 'unknown', text: '상태 확인 필요', color: 'gray' }
  end
end
