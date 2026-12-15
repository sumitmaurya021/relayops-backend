# frozen_string_literal: true

require "net/http"
require "openssl"
require "resolv"
require "ipaddr"

class WebhookDispatcher
  TIMEOUT_SECONDS = 10

  Result = Struct.new(:success?, :status_code, :body, :latency_ms, :error_message, keyword_init: true)

  def self.call(event)
    new(event).call
  end

  def initialize(event)
    @event = event
    @endpoint = event.endpoint
  end

  def call
    started_at = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    payload_json = @event.payload.to_json
    signature = "sha256=#{OpenSSL::HMAC.hexdigest('SHA256', @endpoint.signing_secret, payload_json)}"

    uri = URI.parse(@endpoint.target_url)
    resolved_ip = resolve_safe_ip!(uri.host)
    http = Net::HTTP.new(uri.host, uri.port)
    http.ipaddr = resolved_ip
    http.use_ssl = (uri.scheme == "https")
    http.open_timeout = TIMEOUT_SECONDS
    http.read_timeout = TIMEOUT_SECONDS

    request = Net::HTTP::Post.new(uri.request_uri)
    request["Content-Type"] = "application/json"
    request["User-Agent"] = "RelayOps-Webhook/1.0"
    request["X-RelayOps-Signature"] = signature
    request["X-RelayOps-Event-Id"] = @event.id
    request.body = payload_json

    response = http.request(request)
    latency_ms = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - started_at) * 1000).round
    success = response.code.to_i.between?(200, 299)

    Result.new(
      success?: success,
      status_code: response.code.to_i,
      body: response.body.to_s.truncate(2000),
      latency_ms: latency_ms
    )
  rescue StandardError => e
    latency_ms = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - started_at) * 1000).round
    Result.new(
      success?: false,
      status_code: nil,
      body: nil,
      latency_ms: latency_ms,
      error_message: "#{e.class}: #{e.message}".truncate(500)
    )
  end

  private

  def resolve_safe_ip!(host)
    ip_str = Resolv.getaddress(host)
    return ip_str unless Rails.env.production?

    ip = IPAddr.new(ip_str)
    if ip.loopback? || ip.private? || ip.link_local? || ip_str == "0.0.0.0" || ip_str == "::"
      raise SecurityError, "Blocked SSRF target IP: #{ip_str}"
    end

    ip_str
  end
end
