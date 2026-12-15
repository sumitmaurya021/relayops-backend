# frozen_string_literal: true

require "rails_helper"

RSpec.describe WebhookSignatureVerifier do
  let(:secret) { "whsec_test_secret_123" }
  let(:body) { '{"event":"payment.succeeded"}' }

  it "returns true for valid raw or sha256= prefixed HMAC signature" do
    sig = OpenSSL::HMAC.hexdigest("SHA256", secret, body)
    expect(described_class.valid?(secret: secret, raw_body: body, signature_header: sig)).to be(true)
    expect(described_class.valid?(secret: secret, raw_body: body, signature_header: "sha256=#{sig}")).to be(true)
  end

  it "returns false for tampered body or wrong signature" do
    sig = OpenSSL::HMAC.hexdigest("SHA256", secret, body)
    expect(described_class.valid?(secret: secret, raw_body: '{"event":"tampered"}', signature_header: sig)).to be(false)
    expect(described_class.valid?(secret: secret, raw_body: body, signature_header: "bad")).to be(false)
  end
end
