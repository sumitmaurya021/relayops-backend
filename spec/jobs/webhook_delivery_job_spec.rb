# frozen_string_literal: true

require "rails_helper"

RSpec.describe WebhookDeliveryJob, type: :job do
  let(:workspace) { Workspace.create!(name: "Job WS", slug: "job-ws") }
  let(:endpoint) { Endpoint.create!(workspace: workspace, name: "EP", target_url: "https://example.com/hook", max_retries: 2) }
  let(:event) do
    WebhookEvent.create!(
      workspace: workspace,
      endpoint: endpoint,
      status: "queued",
      payload: { type: "order.created" },
      received_at: Time.current
    )
  end

  it "marks event as delivered when dispatcher succeeds" do
    allow(WebhookDispatcher).to receive(:call).and_return(
      WebhookDispatcher::Result.new(success?: true, status_code: 200, body: "ok", latency_ms: 42)
    )

    described_class.perform_now(event.id)
    event.reload
    expect(event.status).to eq("delivered")
    expect(event.attempts_count).to eq(1)
    expect(event.delivery_attempts.count).to eq(1)
  end

  it "moves event to dlq when max_retries is reached" do
    allow(WebhookDispatcher).to receive(:call).and_return(
      WebhookDispatcher::Result.new(success?: false, status_code: 500, body: "err", latency_ms: 15)
    )

    described_class.perform_now(event.id)
    expect(event.reload.status).to eq("failed")

    described_class.perform_now(event.id)
    expect(event.reload.status).to eq("dlq")
    expect(event.attempts_count).to eq(2)
  end
end
