# frozen_string_literal: true

module Api
  module V1
    class BillingController < ApplicationController
      include Authenticable

      before_action :authenticate_user!
      before_action -> { set_workspace_and_authorize! }

      def show
        limits = PlanEntitlement.limits_for(current_workspace.plan_tier)
        used = PlanEntitlement.monthly_events_used(current_workspace)

        render json: {
          plan_tier: current_workspace.plan_tier,
          usage: {
            monthly_events_used: used,
            monthly_events_limit: limits[:monthly_events],
            endpoints_used: current_workspace.endpoints.count,
            max_endpoints: limits[:max_endpoints].infinite? ? "unlimited" : limits[:max_endpoints]
          }
        }, status: :ok
      end
    end
  end
end
