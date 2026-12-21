require "net/http"
require "json"
require "uri"

# HTTP client for sending notification requests to the external notification_service.
class NotificationClient
  # Raised when the notification service responds with a non-2xx HTTP status.
  class RequestError < StandardError; end

  # Sends a notification payload via HTTP POST to `notification_service/notifications`
  # using a short-lived internal service JWT for authentication.
  def self.notify(payload)
    base_url = ENV.fetch("NOTIFICATION_SERVICE_URL", "http://localhost:3001")
    uri = URI.join("#{base_url.chomp('/')}/", "notifications")

    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = uri.scheme == "https"
    http.open_timeout = 5
    http.read_timeout = 5

    # Mint a short-lived service-to-service JWT for the notification service.
    token = InternalJwt.encode(issuer: "order_api", audience: "notification_service")
    request = Net::HTTP::Post.new(uri.request_uri)
    request["Content-Type"] = "application/json"
    request["Authorization"] = "Bearer #{token}"
    request.body = payload.to_json

    response = http.request(request)
    unless response.is_a?(Net::HTTPSuccess)
      raise RequestError, "Notification service returned HTTP #{response.code}: #{response.body}"
    end

    JSON.parse(response.body)
  end
end
