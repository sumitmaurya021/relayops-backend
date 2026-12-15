# frozen_string_literal: true

require "rails_helper"

RSpec.describe Workspace, type: :model do
  it "validates presence and format of slug and plan_tier" do
    ws = described_class.new(name: "Acme Corp", slug: "Acme-Corp", plan_tier: "free")
    expect(ws).to be_valid
    expect(ws.slug).to eq("acme-corp")

    ws.plan_tier = "invalid_plan"
    expect(ws).not_to be_valid
  end

  it "enforces unique slug case-insensitively" do
    described_class.create!(name: "Acme", slug: "acme")
    dup = described_class.new(name: "Acme 2", slug: "ACME")
    expect(dup).not_to be_valid
  end
end
