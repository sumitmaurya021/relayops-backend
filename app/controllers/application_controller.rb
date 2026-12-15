# frozen_string_literal: true

class ApplicationController < ActionController::API
  rescue_from StandardError, with: :handle_internal_error
  rescue_from ActiveRecord::RecordNotFound, with: :handle_not_found
  rescue_from ActionController::ParameterMissing, with: :handle_bad_request

  private

  def handle_not_found(error)
    render json: { error: "not_found", message: error.message }, status: :not_found
  end

  def handle_bad_request(error)
    render json: { error: "bad_request", message: error.message }, status: :bad_request
  end

  def handle_internal_error(error)
    Rails.logger.error("[UnhandledError] #{error.class}: #{error.message}\n#{error.backtrace&.first(5)&.join("\n")}")
    message = Rails.env.production? ? "Internal server error" : error.message
    render json: { error: "internal_server_error", message: message }, status: :internal_server_error
  end
end
