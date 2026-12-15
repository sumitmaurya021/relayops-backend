# frozen_string_literal: true

require "rails_helper"

RSpec.describe "V1::Ingest", type: :request do
  let(:workspace) { Workspace.create!(name: "Ingest WS", slug: "ingest-ws") }
  let(:endpoint) { Endpoint.create!(workspace: workspace, name: "Stripe", target_url: "https://example.com/hook") }
  let(:payload) { { id: "evt_123", type: "invoice.paid", amount: 2900 }.to_json }

  def sign(body, secret)
    "sha256=#{OpenSSL::HMAC.hexdigest('SHA256', secret, body)}"
  end

  it "ingests a valid signed webhook and deduplicates by external_event_id" do
    headers = {
      "CONTENT_TYPE" => "application/json",
      "X-RelayOps-Signature" => sign(payload, endpoint.signing_secret)
    }

    post "/v1/ingest/#{endpoint.ingest_token}", params: payload, headers: headers
    expect(response).to have_http_status(:accepted)
    event_id = response.parsed_body["event_id"]

    # Duplicate delivery returns 200 OK without creating a new record
    expect do
      post "/v1/ingest/#{endpoint.ingest_token}", params: payload, headers: headers
    end.not_to change(WebhookEvent, :count)
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body["event_id"]).to eq(event_id)
    expect(response.parsed_body["duplicate"]).to be(true)
  end

  it "rejects invalid signature with 401 and inactive endpoint with 404" do
    post "/v1/ingest/#{endpoint.ingest_token}",
         params: payload,
         headers: { "CONTENT_TYPE" => "application/json", "X-RelayOps-Signature" => "sha256=invalid" }
    expect(response).to have_http_status(:unauthorized)

    endpoint.update!(is_active: false)
    post "/v1/ingest/#{endpoint.ingest_token}",
         params: payload,
         headers: { "CONTENT_TYPE" => "application/json", "X-RelayOps-Signature" => sign(payload, endpoint.signing_secret) }
    expect(response).to have_http_status(:not_found)
  end
end
