# frozen_string_literal: true

require "rails_helper"

RSpec.describe SchemaDriftDetector do
  it "detects added and removed nested keys" do
    baseline = %w[amount customer customer.id]
    current = { "amount" => 100, "customer" => { "id" => "cus_1", "email" => "a@b.com" } }

    result = described_class.diff(baseline_keys: baseline, current_payload: current)
    expect(result[:drifted]).to be(true)
    expect(result[:added]).to eq(["customer.email"])
    expect(result[:removed]).to eq([])
  end
end
