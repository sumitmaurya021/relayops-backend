# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Billing & Entitlements", type: :request do
  let(:owner) { User.create!(name: "Owner", email: "bill@example.com", password: "password123") }
  let(:workspace) { Workspace.create!(name: "Bill WS", slug: "bill-ws", plan_tier: "free") }

  before { Membership.create!(workspace: workspace, user: owner, role: "owner") }

  it "returns current plan and usage via GET /billing" do
    headers = { "Authorization" => "Bearer #{JwtService.encode(user_id: owner.id)}" }
    get "/api/v1/workspaces/#{workspace.id}/billing", headers: headers

    expect(response).to have_http_status(:ok)
    expect(response.parsed_body["plan_tier"]).to eq("free")
    expect(response.parsed_body["usage"]["monthly_events_limit"]).to eq(10_000)
  end

  it "upgrades workspace plan via signed billing webhook and rejects invalid signature" do
    body = {
      workspace_id: workspace.id,
      external_subscription_id: "sub_123",
      plan_tier: "pro",
      status: "active"
    }.to_json
    secret = ENV.fetch("BILLING_WEBHOOK_SECRET", Rails.application.secret_key_base)
    sig = "sha256=#{OpenSSL::HMAC.hexdigest('SHA256', secret, body)}"

    post "/v1/billing/webhook", params: body, headers: { "CONTENT_TYPE" => "application/json", "X-Billing-Signature" => "bad" }
    expect(response).to have_http_status(:unauthorized)

    post "/v1/billing/webhook", params: body, headers: { "CONTENT_TYPE" => "application/json", "X-Billing-Signature" => sig }
    expect(response).to have_http_status(:ok)
    expect(workspace.reload.plan_tier).to eq("pro")
  end
end
