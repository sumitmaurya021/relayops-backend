# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Auth", type: :request do
  describe "POST /api/v1/auth/register" do
    it "creates user, workspace, and owner membership" do
      post "/api/v1/auth/register", params: {
        name: "Sumit",
        email: "sumit@example.com",
        password: "password123",
        workspace_name: "Acme Ops"
      }

      expect(response).to have_http_status(:created)
      body = response.parsed_body
      expect(body["token"]).to be_present
      expect(body["user"]["email"]).to eq("sumit@example.com")
      expect(body["workspace"]["name"]).to eq("Acme Ops")
    end

    it "rejects short password with 422" do
      post "/api/v1/auth/register", params: {
        name: "Sumit",
        email: "sumit2@example.com",
        password: "123",
        workspace_name: "Acme Ops"
      }

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "POST /api/v1/auth/login & GET /api/v1/auth/me" do
    let!(:user) { User.create!(name: "Sumit", email: "login@example.com", password: "password123") }

    it "logs in with valid credentials and fetches /me" do
      post "/api/v1/auth/login", params: { email: "login@example.com", password: "password123" }
      expect(response).to have_http_status(:ok)
      token = response.parsed_body["token"]

      get "/api/v1/auth/me", headers: { "Authorization" => "Bearer #{token}" }
      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["user"]["email"]).to eq("login@example.com")
    end

    it "returns 401 for wrong password or missing token" do
      post "/api/v1/auth/login", params: { email: "login@example.com", password: "wrong" }
      expect(response).to have_http_status(:unauthorized)

      get "/api/v1/auth/me"
      expect(response).to have_http_status(:unauthorized)
    end
  end
end
