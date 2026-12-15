# frozen_string_literal: true

module V1
  class IngestController < ApplicationController
    MAX_PAYLOAD_BYTES = 1.megabyte

    def create
      endpoint = Endpoint.active.find_by(ingest_token: params[:ingest_token])
      return render json: { error: "not_found", message: "Endpoint not found or inactive" }, status: :not_found unless endpoint

      raw_body = request.raw_post.to_s
      if raw_body.bytesize > MAX_PAYLOAD_BYTES
        return render json: { error: "payload_too_large", message: "Payload exceeds 1MB limit" }, status: :content_too_large
      end

      signature = request.headers["X-RelayOps-Signature"] || request.headers["X-Hub-Signature-256"]
      unless WebhookSignatureVerifier.valid?(secret: endpoint.signing_secret, raw_body: raw_body, signature_header: signature)
        return render json: { error: "unauthorized", message: "Invalid webhook signature" }, status: :unauthorized
      end

      parsed_payload = parse_json_payload(raw_body)
      return render json: { error: "bad_request", message: "Invalid JSON payload" }, status: :bad_request if parsed_payload.nil?

      external_id = request.headers["X-RelayOps-Event-Id"] || parsed_payload["id"]
      if external_id.present?
        existing = endpoint.webhook_events.find_by(external_event_id: external_id)
        if existing
          return render json: { event_id: existing.id, status: existing.status, duplicate: true }, status: :ok
        end
      end

      event = WebhookEvent.create!(
        workspace: endpoint.workspace,
        endpoint: endpoint,
        external_event_id: external_id,
        event_type: request.headers["X-RelayOps-Event-Type"] || parsed_payload["type"] || "unknown",
        status: "queued",
        headers: sanitized_headers,
        payload: parsed_payload,
        received_at: Time.current
      )

      WebhookDeliveryJob.perform_later(event.id)

      render json: { event_id: event.id, status: event.status }, status: :accepted
    end

    private

    def parse_json_payload(raw_body)
      return {} if raw_body.blank?

      data = JSON.parse(raw_body)
      data.is_a?(Hash) ? data : { "data" => data }
    rescue JSON::ParserError
      nil
    end

    def sanitized_headers
      request.headers.env.each_with_object({}) do |(k, v), acc|
        next unless k.start_with?("HTTP_")
        next if k == "HTTP_AUTHORIZATION"

        acc[k.delete_prefix("HTTP_").downcase] = v.to_s
      end
    end
  end
end
