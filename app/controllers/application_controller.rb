# Base API controller that mixes in client JWT authentication helpers.
class ApplicationController < ActionController::API
  include Authenticatable
end
