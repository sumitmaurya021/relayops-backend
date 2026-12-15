# frozen_string_literal: true

class HealthController < ApplicationController
  def show
    render json: {
      status: "ok",
      service: "relayops-api",
      timestamp: Time.current.iso8601
    }, status: :ok
  end
end
