# frozen_string_literal: true

module Authenticable
  extend ActiveSupport::Concern

  included do
    attr_reader :current_user, :current_workspace, :current_membership
  end

  private

  def authenticate_user!
    token = extract_bearer_token
    return render_unauthorized("Missing authentication token") if token.blank?

    payload = JwtService.decode(token)
    @current_user = User.find_by(id: payload[:user_id])
    render_unauthorized("Invalid user") unless @current_user
  rescue JwtService::DecodeError => e
    render_unauthorized(e.message)
  end

  def set_workspace_and_authorize!(*allowed_roles)
    @current_workspace = Workspace.find_by(id: params[:workspace_id])
    return render_not_found_error("Workspace not found") unless @current_workspace

    @current_membership = @current_workspace.memberships.find_by(user_id: @current_user.id)
    return render_forbidden("You are not a member of this workspace") unless @current_membership

    return if allowed_roles.empty? || allowed_roles.map(&:to_s).include?(@current_membership.role)

    render_forbidden("Insufficient permissions for this action")
  end

  def extract_bearer_token
    header = request.headers["Authorization"].to_s
    return header.delete_prefix("Bearer ").strip if header.start_with?("Bearer ")
    return nil unless respond_to?(:cookies, true)

    cookies.encrypted[:relayops_token]
  end

  def render_unauthorized(message)
    render json: { error: "unauthorized", message: message }, status: :unauthorized
  end

  def render_forbidden(message)
    render json: { error: "forbidden", message: message }, status: :forbidden
  end

  def render_not_found_error(message)
    render json: { error: "not_found", message: message }, status: :not_found
  end
end
