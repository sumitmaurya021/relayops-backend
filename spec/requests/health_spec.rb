# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Health API", type: :request do
  describe "GET /health" do
    it "returns 200 OK with service status" do
      get "/health"

      expect(response).to have_http_status(:ok)
      body = response.parsed_body
      expect(body["status"]).to eq("ok")
      expect(body["service"]).to eq("relayops-api")
      expect(body["timestamp"]).to be_present
    end
  end
end
