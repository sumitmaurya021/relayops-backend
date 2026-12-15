# frozen_string_literal: true

require "net/http"

class AlertNotifier
  def self.notify_workspace(workspace, message)
    workspace.alert_channels.where(is_active: true).find_each do |channel|
      next unless channel.channel_type == "slack"

      post_slack(channel.target, message)
    end
  end

  def self.post_slack(webhook_url, message)
    uri = URI.parse(webhook_url)
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = (uri.scheme == "https")
    http.open_timeout = 5
    http.read_timeout = 5

    req = Net::HTTP::Post.new(uri.request_uri, "Content-Type" => "application/json")
    req.body = { text: message }.to_json
    http.request(req)
  rescue StandardError => e
    Rails.logger.warn("[AlertNotifier] Slack delivery failed: #{e.message}")
  end
end
