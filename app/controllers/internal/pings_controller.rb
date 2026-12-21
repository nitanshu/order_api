module Internal
  # Internal health/connectivity endpoint authenticated for peer microservices.
  class PingsController < ApplicationController
    include InternalAuthenticatable

    before_action -> { authenticate_internal_service!(expected_audience: "order_api", allowed_issuers: [ "notification_service" ]) }

    # GET /internal/ping
    # Confirms service availability and echoes the authenticated calling service name.
    def show
      render json: { status: "ok", service: "order_api", caller: @calling_service }, status: :ok
    end
  end
end
