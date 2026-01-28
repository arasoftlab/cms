class SnmpDevice < ApplicationRecord
  # 암호화 (SNMP v3 비밀번호)
  encrypts :encrypted_auth_password, :encrypted_priv_password

  # 유효성 검사
  validates :name, presence: true
  validates :host, presence: true, uniqueness: true
  validates :port, numericality: { only_integer: true, greater_than: 0 }
  validates :snmp_version, inclusion: { in: %w[1 2c 3] }
  validates :device_type, inclusion: { in: %w[unknown server network ups printer storage other] }
  validates :security_level, inclusion: { in: %w[noAuthNoPriv authNoPriv authPriv] }, if: -> { snmp_version == '3' }
  validates :auth_protocol, inclusion: { in: %w[md5 sha sha256 sha384 sha512] }, if: -> { snmp_version == '3' && security_level != 'noAuthNoPriv' }
  validates :priv_protocol, inclusion: { in: %w[des aes aes128 aes192 aes256] }, if: -> { snmp_version == '3' && security_level == 'authPriv' }
  validates :security_name, presence: true, if: -> { snmp_version == '3' }

  # 스코프
  scope :active, -> { where(active: true) }
  scope :ordered, -> { order(position: :asc, name: :asc) }
  scope :by_type, ->(type) { where(device_type: type) }

  # SNMP v3 보안 수준
  SECURITY_LEVELS = {
    'noAuthNoPriv' => { name: '인증 없음', description: '인증 및 암호화 없음' },
    'authNoPriv' => { name: '인증만', description: '인증만 사용 (암호화 없음)' },
    'authPriv' => { name: '인증+암호화', description: '인증 및 암호화 모두 사용' }
  }.freeze

  # 인증 프로토콜
  AUTH_PROTOCOLS = {
    'md5' => 'MD5',
    'sha' => 'SHA-1',
    'sha256' => 'SHA-256',
    'sha384' => 'SHA-384',
    'sha512' => 'SHA-512'
  }.freeze

  # 암호화 프로토콜
  PRIV_PROTOCOLS = {
    'des' => 'DES',
    'aes' => 'AES-128',
    'aes128' => 'AES-128',
    'aes192' => 'AES-192',
    'aes256' => 'AES-256'
  }.freeze

  # 가상 속성 (비밀번호)
  def auth_password
    encrypted_auth_password
  end

  def auth_password=(value)
    self.encrypted_auth_password = value if value.present?
  end

  def priv_password
    encrypted_priv_password
  end

  def priv_password=(value)
    self.encrypted_priv_password = value if value.present?
  end

  # 장비 유형
  DEVICE_TYPES = {
    'unknown' => { name: '알 수 없음', icon: 'question-mark-circle', color: '#94a3b8' },
    'server' => { name: '서버', icon: 'server', color: '#3b82f6' },
    'network' => { name: '네트워크', icon: 'globe-alt', color: '#10b981' },
    'ups' => { name: 'UPS', icon: 'lightning-bolt', color: '#f59e0b' },
    'printer' => { name: '프린터', icon: 'printer', color: '#8b5cf6' },
    'storage' => { name: '스토리지', icon: 'database', color: '#ec4899' },
    'other' => { name: '기타', icon: 'cube', color: '#64748b' }
  }.freeze

  # 표준 SNMP OIDs (MIB-II)
  STANDARD_OIDS = {
    # 시스템 정보 (1.3.6.1.2.1.1)
    sys_descr: '1.3.6.1.2.1.1.1.0',
    sys_object_id: '1.3.6.1.2.1.1.2.0',
    sys_uptime: '1.3.6.1.2.1.1.3.0',
    sys_contact: '1.3.6.1.2.1.1.4.0',
    sys_name: '1.3.6.1.2.1.1.5.0',
    sys_location: '1.3.6.1.2.1.1.6.0',
    sys_services: '1.3.6.1.2.1.1.7.0',

    # 인터페이스 정보 (1.3.6.1.2.1.2)
    if_number: '1.3.6.1.2.1.2.1.0',

    # 호스트 리소스 (1.3.6.1.2.1.25)
    hr_system_uptime: '1.3.6.1.2.1.25.1.1.0',
    hr_system_date: '1.3.6.1.2.1.25.1.2.0',
    hr_system_num_users: '1.3.6.1.2.1.25.1.5.0',
    hr_system_processes: '1.3.6.1.2.1.25.1.6.0',
    hr_memory_size: '1.3.6.1.2.1.25.2.2.0'
  }.freeze

  # OID 트리 (장비 검색용)
  WALK_OIDS = {
    interfaces: '1.3.6.1.2.1.2.2.1',      # ifTable
    ip_addresses: '1.3.6.1.2.1.4.20.1',   # ipAddrTable
    storage: '1.3.6.1.2.1.25.2.3.1',      # hrStorageTable
    processors: '1.3.6.1.2.1.25.3.3.1',   # hrProcessorTable
    devices: '1.3.6.1.2.1.25.3.2.1'       # hrDeviceTable
  }.freeze

  # 커스텀 OID 저장/조회
  serialize :custom_oids, coder: JSON

  # SNMP 연결 테스트 및 기본 정보 조회
  def test_connection
    result = fetch_system_info
    if result[:success]
      update(
        last_checked_at: Time.current,
        last_status: 'connected',
        sys_descr: result[:data][:sys_descr],
        sys_object_id: result[:data][:sys_object_id],
        sys_name: result[:data][:sys_name],
        sys_contact: result[:data][:sys_contact],
        sys_location: result[:data][:sys_location],
        sys_uptime: result[:data][:sys_uptime]
      )
      # 장비 유형 자동 감지
      detect_device_type(result[:data]) if device_type == 'unknown'
      result
    else
      update(last_checked_at: Time.current, last_status: 'error')
      result
    end
  end

  # 시스템 정보 조회
  def fetch_system_info
    oids = [
      STANDARD_OIDS[:sys_descr],
      STANDARD_OIDS[:sys_object_id],
      STANDARD_OIDS[:sys_uptime],
      STANDARD_OIDS[:sys_contact],
      STANDARD_OIDS[:sys_name],
      STANDARD_OIDS[:sys_location]
    ]
    result = fetch_snmp_data(oids)
    return result unless result[:success]

    {
      success: true,
      data: {
        sys_descr: result[:data][STANDARD_OIDS[:sys_descr]],
        sys_object_id: result[:data][STANDARD_OIDS[:sys_object_id]],
        sys_uptime: result[:data][STANDARD_OIDS[:sys_uptime]],
        sys_contact: result[:data][STANDARD_OIDS[:sys_contact]],
        sys_name: result[:data][STANDARD_OIDS[:sys_name]],
        sys_location: result[:data][STANDARD_OIDS[:sys_location]]
      }
    }
  end

  # 인터페이스 정보 조회
  def fetch_interfaces
    result = snmp_walk(WALK_OIDS[:interfaces])
    return result unless result[:success]

    interfaces = []
    data = result[:data]

    # ifIndex 목록 추출
    indices = data.keys.select { |k| k.start_with?('1.3.6.1.2.1.2.2.1.1.') }.map { |k| k.split('.').last }

    indices.each do |idx|
      interfaces << {
        index: idx.to_i,
        descr: data["1.3.6.1.2.1.2.2.1.2.#{idx}"],
        type: data["1.3.6.1.2.1.2.2.1.3.#{idx}"]&.to_i,
        mtu: data["1.3.6.1.2.1.2.2.1.4.#{idx}"]&.to_i,
        speed: data["1.3.6.1.2.1.2.2.1.5.#{idx}"]&.to_i,
        phys_address: format_mac_address(data["1.3.6.1.2.1.2.2.1.6.#{idx}"]),
        admin_status: data["1.3.6.1.2.1.2.2.1.7.#{idx}"]&.to_i,
        oper_status: data["1.3.6.1.2.1.2.2.1.8.#{idx}"]&.to_i,
        in_octets: data["1.3.6.1.2.1.2.2.1.10.#{idx}"]&.to_i,
        out_octets: data["1.3.6.1.2.1.2.2.1.16.#{idx}"]&.to_i,
        in_errors: data["1.3.6.1.2.1.2.2.1.14.#{idx}"]&.to_i,
        out_errors: data["1.3.6.1.2.1.2.2.1.20.#{idx}"]&.to_i
      }
    end

    { success: true, data: interfaces }
  end

  # 스토리지 정보 조회
  def fetch_storage
    result = snmp_walk(WALK_OIDS[:storage])
    return result unless result[:success]

    storages = []
    data = result[:data]

    indices = data.keys.select { |k| k.start_with?('1.3.6.1.2.1.25.2.3.1.1.') }.map { |k| k.split('.').last }

    indices.each do |idx|
      unit = data["1.3.6.1.2.1.25.2.3.1.4.#{idx}"]&.to_i || 1
      size = data["1.3.6.1.2.1.25.2.3.1.5.#{idx}"]&.to_i || 0
      used = data["1.3.6.1.2.1.25.2.3.1.6.#{idx}"]&.to_i || 0

      storages << {
        index: idx.to_i,
        type: data["1.3.6.1.2.1.25.2.3.1.2.#{idx}"],
        descr: data["1.3.6.1.2.1.25.2.3.1.3.#{idx}"],
        allocation_units: unit,
        size: size * unit,
        used: used * unit,
        percent_used: size > 0 ? ((used.to_f / size) * 100).round(1) : 0
      }
    end

    { success: true, data: storages }
  end

  # 프로세서 정보 조회
  def fetch_processors
    result = snmp_walk(WALK_OIDS[:processors])
    return result unless result[:success]

    processors = []
    data = result[:data]

    indices = data.keys.select { |k| k.start_with?('1.3.6.1.2.1.25.3.3.1.1.') }.map { |k| k.split('.').last }

    indices.each do |idx|
      processors << {
        index: idx.to_i,
        load: data["1.3.6.1.2.1.25.3.3.1.2.#{idx}"]&.to_i
      }
    end

    { success: true, data: processors }
  end

  # 특정 OID 조회
  def fetch_oid(oid)
    fetch_snmp_data([oid])
  end

  # 여러 OID 조회
  def fetch_oids(oids)
    fetch_snmp_data(oids)
  end

  # 업타임을 읽기 쉬운 형식으로 변환
  def uptime_formatted
    return '-' unless sys_uptime.present?

    ticks = sys_uptime.to_i
    seconds = ticks / 100
    days = seconds / 86400
    hours = (seconds % 86400) / 3600
    minutes = (seconds % 3600) / 60

    parts = []
    parts << "#{days}일" if days > 0
    parts << "#{hours}시간" if hours > 0
    parts << "#{minutes}분" if minutes > 0
    parts.join(' ').presence || '0분'
  end

  # 장비 유형 정보
  def device_type_info
    DEVICE_TYPES[device_type] || DEVICE_TYPES['unknown']
  end

  # IP 대역 스캔으로 SNMP 장비 검색 (클래스 메서드)
  def self.scan_network(network, options = {})
    require 'snmp'
    require 'ipaddr'

    community = options[:community] || 'public'
    port = options[:port] || 161
    timeout = options[:timeout] || 1
    snmp_version = options[:snmp_version] || '2c'

    found_devices = []
    ip_range = IPAddr.new(network)

    ip_range.to_range.each do |ip|
      next if ip.to_s.end_with?('.0') || ip.to_s.end_with?('.255') # 네트워크/브로드캐스트 주소 제외

      begin
        manager_opts = {
          host: ip.to_s,
          port: port,
          community: community,
          timeout: timeout,
          retries: 0,
          version: snmp_version == '1' ? :SNMPv1 : :SNMPv2c
        }

        SNMP::Manager.open(manager_opts) do |manager|
          response = manager.get(['1.3.6.1.2.1.1.1.0', '1.3.6.1.2.1.1.5.0'])
          sys_descr = nil
          sys_name = nil

          response.each_varbind do |vb|
            next if vb.value.is_a?(SNMP::NoSuchObject) || vb.value.is_a?(SNMP::NoSuchInstance)
            
            if vb.oid.to_s == '1.3.6.1.2.1.1.1.0'
              sys_descr = vb.value.to_s
            elsif vb.oid.to_s == '1.3.6.1.2.1.1.5.0'
              sys_name = vb.value.to_s
            end
          end

          if sys_descr.present? || sys_name.present?
            found_devices << {
              host: ip.to_s,
              sys_descr: sys_descr,
              sys_name: sys_name,
              exists: SnmpDevice.exists?(host: ip.to_s)
            }
          end
        end
      rescue SNMP::RequestTimeout
        # 타임아웃은 무시 (장비 없음)
      rescue => e
        Rails.logger.debug "SNMP 스캔 오류 (#{ip}): #{e.message}"
      end
    end

    found_devices
  end

  private

  def fetch_snmp_data(oids)
    require 'snmp'

    manager_opts = build_snmp_options

    data = {}
    SNMP::Manager.open(manager_opts) do |manager|
      response = manager.get(oids)
      response.each_varbind do |vb|
        unless vb.value.is_a?(SNMP::NoSuchObject) || vb.value.is_a?(SNMP::NoSuchInstance)
          data[vb.oid.to_s] = vb.value.to_s
        end
      end
    end

    { success: true, data: data }
  rescue SNMP::RequestTimeout
    { success: false, error: "연결 시간 초과 (#{host}:#{port})" }
  rescue => e
    { success: false, error: e.message }
  end

  def snmp_walk(oid)
    require 'snmp'

    manager_opts = build_snmp_options

    data = {}
    SNMP::Manager.open(manager_opts) do |manager|
      manager.walk(oid) do |vb|
        unless vb.value.is_a?(SNMP::NoSuchObject) || vb.value.is_a?(SNMP::NoSuchInstance)
          data[vb.oid.to_s] = vb.value.to_s
        end
      end
    end

    { success: true, data: data }
  rescue SNMP::RequestTimeout
    { success: false, error: "연결 시간 초과" }
  rescue => e
    { success: false, error: e.message }
  end

  def build_snmp_options
    opts = {
      host: host,
      port: port,
      timeout: timeout || 3,
      retries: retries || 1
    }

    case snmp_version
    when '1'
      opts[:version] = :SNMPv1
      opts[:community] = community
    when '2c'
      opts[:version] = :SNMPv2c
      opts[:community] = community
    when '3'
      opts[:version] = :SNMPv3
      opts[:username] = security_name
      opts[:context] = context_name if context_name.present?

      case security_level
      when 'noAuthNoPriv'
        opts[:security_level] = :no_auth_no_priv
      when 'authNoPriv'
        opts[:security_level] = :auth_no_priv
        opts[:auth_protocol] = map_auth_protocol(auth_protocol)
        opts[:auth_password] = auth_password
      when 'authPriv'
        opts[:security_level] = :auth_priv
        opts[:auth_protocol] = map_auth_protocol(auth_protocol)
        opts[:auth_password] = auth_password
        opts[:priv_protocol] = map_priv_protocol(priv_protocol)
        opts[:priv_password] = priv_password
      end
    end

    opts
  end

  def map_auth_protocol(protocol)
    case protocol
    when 'md5' then :md5
    when 'sha', 'sha1' then :sha
    when 'sha256' then :sha256
    when 'sha384' then :sha384
    when 'sha512' then :sha512
    else :md5
    end
  end

  def map_priv_protocol(protocol)
    case protocol
    when 'des' then :des
    when 'aes', 'aes128' then :aes
    when 'aes192' then :aes192
    when 'aes256' then :aes256
    else :des
    end
  end

  def detect_device_type(data)
    sys_descr = data[:sys_descr].to_s.downcase
    sys_oid = data[:sys_object_id].to_s

    detected_type = if sys_descr.include?('ups') || sys_oid.include?('1.3.6.1.4.1.318') # APC
                      'ups'
                    elsif sys_descr.include?('cisco') || sys_descr.include?('switch') || 
                          sys_descr.include?('router') || sys_descr.include?('juniper')
                      'network'
                    elsif sys_descr.include?('linux') || sys_descr.include?('windows') || 
                          sys_descr.include?('vmware') || sys_descr.include?('esxi')
                      'server'
                    elsif sys_descr.include?('printer') || sys_descr.include?('ricoh') || 
                          sys_descr.include?('xerox') || sys_descr.include?('hp laserjet')
                      'printer'
                    elsif sys_descr.include?('nas') || sys_descr.include?('synology') || 
                          sys_descr.include?('qnap') || sys_descr.include?('storage')
                      'storage'
                    else
                      'unknown'
                    end

    update(device_type: detected_type)
  end

  def format_mac_address(raw)
    return nil unless raw.present?
    
    # 바이너리 MAC 주소를 읽기 쉬운 형식으로 변환
    if raw.length == 6
      raw.bytes.map { |b| b.to_s(16).rjust(2, '0') }.join(':').upcase
    else
      raw
    end
  end
end
