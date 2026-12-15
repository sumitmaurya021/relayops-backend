# frozen_string_literal: true

require "openssl"

class WebhookSignatureVerifier
  def self.valid?(secret:, raw_body:, signature_header:)
    return false if secret.blank? || raw_body.nil? || signature_header.blank?

    provided = signature_header.to_s.strip.delete_prefix("sha256=")
    expected = OpenSSL::HMAC.hexdigest("SHA256", secret, raw_body)

    return false unless provided.bytesize == expected.bytesize

    ActiveSupport::SecurityUtils.secure_compare(expected, provided)
  end
end
