# frozen_string_literal: true

if defined?(Rack::Attack)
  Rack::Attack.throttle("auth/login/ip", limit: 10, period: 1.minute) do |req|
    req.ip if req.path.match?(%r{\A/api/v1/auth/login(?:\.[^/]+)?\z}) && req.post?
  end

  Rack::Attack.throttle("ingest/ip", limit: 300, period: 1.minute) do |req|
    req.ip if req.path.start_with?("/v1/ingest/") && req.post?
  end
end
