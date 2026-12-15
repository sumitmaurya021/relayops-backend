# frozen_string_literal: true

require "rails_helper"

RSpec.describe Endpoint, type: :model do
  let(:workspace) { Workspace.create!(name: "Test WS", slug: "test-ws") }

  it "auto-generates ingest_token and signing_secret on create" do
    ep = described_class.create!(workspace: workspace, name: "Stripe Prod", target_url: "https://api.example.com/webhooks")
    expect(ep.ingest_token).to start_with("ep_")
    expect(ep.signing_secret).to start_with("whsec_")
  end

  it "rejects invalid target_url" do
    ep = described_class.new(workspace: workspace, name: "Bad", target_url: "ftp://example.com")
    expect(ep).not_to be_valid
    expect(ep.errors[:target_url]).to be_present
  end
end
