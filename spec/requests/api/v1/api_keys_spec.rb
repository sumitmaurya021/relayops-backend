# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::ApiKeys", type: :request do
  let(:owner) { User.create!(name: "Owner", email: "owner@example.com", password: "password123") }
  let(:dev) { User.create!(name: "Dev", email: "dev@example.com", password: "password123") }
  let(:outsider) { User.create!(name: "Outsider", email: "outsider@example.com", password: "password123") }
  let(:workspace) { Workspace.create!(name: "WS", slug: "ws-keys") }

  before do
    Membership.create!(workspace: workspace, user: owner, role: "owner")
    Membership.create!(workspace: workspace, user: dev, role: "developer")
  end

  it "allows owner to create, list, and revoke API keys without exposing raw_key on list" do
    token = JwtService.encode(user_id: owner.id)
    headers = { "Authorization" => "Bearer #{token}" }

    post "/api/v1/workspaces/#{workspace.id}/api_keys", params: { name: "Prod Key" }, headers: headers
    expect(response).to have_http_status(:created)
    created = response.parsed_body["api_key"]
    expect(created["raw_key"]).to start_with("rk_live_")
    expect(ApiKey.authenticate(created["raw_key"])).to be_present

    get "/api/v1/workspaces/#{workspace.id}/api_keys", headers: headers
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body["api_keys"].first).not_to have_key("raw_key")

    delete "/api/v1/workspaces/#{workspace.id}/api_keys/#{created['id']}", headers: headers
    expect(response).to have_http_status(:ok)
    expect(ApiKey.authenticate(created["raw_key"])).to be_nil
  end

  it "forbids developer and outsider from managing API keys" do
    dev_token = JwtService.encode(user_id: dev.id)
    post "/api/v1/workspaces/#{workspace.id}/api_keys",
         params: { name: "Dev Key" },
         headers: { "Authorization" => "Bearer #{dev_token}" }
    expect(response).to have_http_status(:forbidden)

    outsider_token = JwtService.encode(user_id: outsider.id)
    get "/api/v1/workspaces/#{workspace.id}/api_keys",
        headers: { "Authorization" => "Bearer #{outsider_token}" }
    expect(response).to have_http_status(:forbidden)
  end
end
