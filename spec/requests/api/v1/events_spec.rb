# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Events", type: :request do
  let(:owner) { User.create!(name: "Owner", email: "ev_owner@example.com", password: "password123") }
  let(:viewer) { User.create!(name: "Viewer", email: "ev_viewer@example.com", password: "password123") }
  let(:workspace) { Workspace.create!(name: "EV WS", slug: "ev-ws") }
  let(:endpoint) { Endpoint.create!(workspace: workspace, name: "EP", target_url: "https://example.com/hook") }
  let!(:event) do
    WebhookEvent.create!(
      workspace: workspace,
      endpoint: endpoint,
      event_type: "invoice.paid",
      status: "dlq",
      payload: { id: "evt_1" },
      received_at: Time.current
    )
  end

  before do
    Membership.create!(workspace: workspace, user: owner, role: "owner")
    Membership.create!(workspace: workspace, user: viewer, role: "viewer")
  end

  it "lists, shows, and replays events for owner, and forbids replay for viewer" do
    owner_headers = { "Authorization" => "Bearer #{JwtService.encode(user_id: owner.id)}" }
    viewer_headers = { "Authorization" => "Bearer #{JwtService.encode(user_id: viewer.id)}" }

    get "/api/v1/workspaces/#{workspace.id}/events", headers: viewer_headers
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body["events"].size).to eq(1)

    get "/api/v1/workspaces/#{workspace.id}/events/#{event.id}", headers: viewer_headers
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body["event"]["payload"]).to eq({ "id" => "evt_1" })

    post "/api/v1/workspaces/#{workspace.id}/events/#{event.id}/replay", headers: viewer_headers
    expect(response).to have_http_status(:forbidden)

    post "/api/v1/workspaces/#{workspace.id}/events/#{event.id}/replay", headers: owner_headers
    expect(response).to have_http_status(:accepted)
    expect(event.reload.status).to eq("queued")
  end
end
