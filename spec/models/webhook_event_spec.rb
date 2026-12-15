# frozen_string_literal: true

require "rails_helper"

RSpec.describe WebhookEvent, type: :model do
  let(:ws1) { Workspace.create!(name: "WS 1", slug: "ws-1") }
  let(:ws2) { Workspace.create!(name: "WS 2", slug: "ws-2") }
  let(:ep1) { Endpoint.create!(workspace: ws1, name: "EP 1", target_url: "https://example.com/1") }
  let(:ep2) { Endpoint.create!(workspace: ws2, name: "EP 2", target_url: "https://example.com/2") }

  it "isolates events by workspace_id" do
    e1 = described_class.create!(workspace: ws1, endpoint: ep1, status: "pending", received_at: Time.current)
    described_class.create!(workspace: ws2, endpoint: ep2, status: "pending", received_at: Time.current)

    expect(described_class.for_workspace(ws1.id)).to eq([e1])
  end

  it "validates status inclusion" do
    event = described_class.new(workspace: ws1, endpoint: ep1, status: "unknown", received_at: Time.current)
    expect(event).not_to be_valid
  end

  it "rejects an endpoint belonging to a different workspace" do
    event = described_class.new(workspace: ws1, endpoint: ep2, status: "pending", received_at: Time.current)
    expect(event).not_to be_valid
    expect(event.errors[:endpoint]).to include("must belong to the same workspace")
  end
end
