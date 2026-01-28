class ProxmoxServer < ApplicationRecord
  # 암호화
  encrypts :encrypted_password, :encrypted_api_token_secret

  # 유효성 검사
  validates :name, presence: true
  validates :host, presence: true
  validates :username, presence: true
  validates :port, numericality: { only_integer: true, greater_than: 0 }

  # 스코프
  scope :active, -> { where(active: true) }
  scope :ordered, -> { order(position: :asc, name: :asc) }

  # 비밀번호 가상 속성
  def password
    encrypted_password
  end

  def password=(value)
    self.encrypted_password = value if value.present?
  end

  def api_token_secret
    encrypted_api_token_secret
  end

  def api_token_secret=(value)
    self.encrypted_api_token_secret = value if value.present?
  end

  # API 연결 테스트
  def test_connection
    result = fetch_api('/api2/json/version')
    if result[:success]
      update(last_checked_at: Time.current, last_status: 'connected')
      result
    else
      update(last_checked_at: Time.current, last_status: 'error')
      result
    end
  end

  # 클러스터 상태 가져오기
  def fetch_cluster_status
    fetch_api('/api2/json/cluster/status')
  end

  # 노드 목록 가져오기
  def fetch_nodes
    fetch_api('/api2/json/nodes')
  end

  # 특정 노드 상태 가져오기
  def fetch_node_status(node_name)
    fetch_api("/api2/json/nodes/#{node_name}/status")
  end

  # VM 목록 가져오기
  def fetch_vms(node_name = nil)
    if node_name
      fetch_api("/api2/json/nodes/#{node_name}/qemu")
    else
      # 모든 노드의 VM 가져오기
      nodes_result = fetch_nodes
      return nodes_result unless nodes_result[:success]

      all_vms = []
      nodes_result[:data].each do |node|
        vms_result = fetch_api("/api2/json/nodes/#{node['node']}/qemu")
        if vms_result[:success]
          vms_result[:data].each do |vm|
            vm['node'] = node['node']
            all_vms << vm
          end
        end
      end
      { success: true, data: all_vms }
    end
  end

  # 컨테이너 목록 가져오기
  def fetch_containers(node_name = nil)
    if node_name
      fetch_api("/api2/json/nodes/#{node_name}/lxc")
    else
      nodes_result = fetch_nodes
      return nodes_result unless nodes_result[:success]

      all_containers = []
      nodes_result[:data].each do |node|
        containers_result = fetch_api("/api2/json/nodes/#{node['node']}/lxc")
        if containers_result[:success]
          containers_result[:data].each do |ct|
            ct['node'] = node['node']
            all_containers << ct
          end
        end
      end
      { success: true, data: all_containers }
    end
  end

  # 스토리지 정보 가져오기
  def fetch_storage(node_name = nil)
    if node_name
      fetch_api("/api2/json/nodes/#{node_name}/storage")
    else
      nodes_result = fetch_nodes
      return nodes_result unless nodes_result[:success]

      all_storage = []
      nodes_result[:data].each do |node|
        storage_result = fetch_api("/api2/json/nodes/#{node['node']}/storage")
        if storage_result[:success]
          storage_result[:data].each do |st|
            st['node'] = node['node']
            all_storage << st
          end
        end
      end
      { success: true, data: all_storage }
    end
  end

  # 전체 대시보드 데이터 가져오기
  def fetch_dashboard_data
    {
      nodes: fetch_nodes,
      vms: fetch_vms,
      containers: fetch_containers,
      storage: fetch_storage,
      cluster: fetch_cluster_status
    }
  end

  private

  def fetch_api(path)
    require 'net/http'
    require 'json'
    require 'openssl'

    uri = URI("https://#{host}:#{port}#{path}")
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true
    http.verify_mode = verify_ssl ? OpenSSL::SSL::VERIFY_PEER : OpenSSL::SSL::VERIFY_NONE
    http.open_timeout = 10
    http.read_timeout = 30

    request = Net::HTTP::Get.new(uri)
    
    # 인증 설정
    if use_api_token && api_token_id.present? && api_token_secret.present?
      request['Authorization'] = "PVEAPIToken=#{username}@#{realm}!#{api_token_id}=#{api_token_secret}"
    else
      # 티켓 기반 인증
      ticket = get_auth_ticket
      return ticket unless ticket[:success]
      request['Cookie'] = "PVEAuthCookie=#{ticket[:ticket]}"
      request['CSRFPreventionToken'] = ticket[:csrf_token]
    end

    response = http.request(request)
    
    if response.code == '200'
      data = JSON.parse(response.body)
      { success: true, data: data['data'] }
    else
      { success: false, error: "HTTP #{response.code}: #{response.message}" }
    end
  rescue => e
    { success: false, error: e.message }
  end

  def get_auth_ticket
    require 'net/http'
    require 'json'
    require 'openssl'

    uri = URI("https://#{host}:#{port}/api2/json/access/ticket")
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true
    http.verify_mode = verify_ssl ? OpenSSL::SSL::VERIFY_PEER : OpenSSL::SSL::VERIFY_NONE
    http.open_timeout = 10
    http.read_timeout = 30

    request = Net::HTTP::Post.new(uri)
    request.set_form_data({
      'username' => "#{username}@#{realm}",
      'password' => password
    })

    response = http.request(request)
    
    if response.code == '200'
      data = JSON.parse(response.body)
      { 
        success: true, 
        ticket: data['data']['ticket'],
        csrf_token: data['data']['CSRFPreventionToken']
      }
    else
      { success: false, error: "인증 실패: #{response.code}" }
    end
  rescue => e
    { success: false, error: "인증 오류: #{e.message}" }
  end
end
