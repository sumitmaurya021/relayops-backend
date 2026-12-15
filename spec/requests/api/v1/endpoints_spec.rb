# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Endpoints", type: :request do
  let(:owner) { User.create!(name: "Owner", email: "ep_owner@example.com", password: "password123") }
  let(:viewer) { User.create!(name: "Viewer", email: "ep_viewer@example.com", password: "password123") }
  let(:workspace) { Workspace.create!(name: "EP WS", slug: "ep-ws") }

  before do
    Membership.create!(workspace: workspace, user: owner, role: "owner")
    Membership.create!(workspace: workspace, user: viewer, role: "viewer")
  end

  it "allows owner to create and list endpoints with masked secret" do
    headers = { "Authorization" => "Bearer #{JwtService.encode(user_id: owner.id)}" }

    post "/api/v1/workspaces/#{workspace.id}/endpoints",
         params: { name: "Stripe", target_url: "https://example.com/hook", source_type: "stripe" },
         headers: headers
    expect(response).to have_http_status(:created)
    expect(response.parsed_body["endpoint"]["signing_secret"]).to start_with("whsec_")

    get "/api/v1/workspaces/#{workspace.id}/endpoints", headers: headers
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body["endpoints"].first["signing_secret"]).to include("...")
  end

  it "forbids viewer from creating endpoints" do
    headers = { "Authorization" => "Bearer #{JwtService.encode(user_id: viewer.id)}" }
    post "/api/v1/workspaces/#{workspace.id}/endpoints",
         params: { name: "Stripe", target_url: "https://example.com/hook" },
         headers: headers
    expect(response).to have_http_status(:forbidden)
  end
end
