require "sidekiq/web"
Rails.application.routes.draw do

  mount Sidekiq::Web => "/sidekiq"
  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check
  get "internal/ping", to: "internal/pings#show"

  post "auth/token", to: "auth#token"
  resources :customers, only: [ :create, :show ]
  resources :orders, only: [ :create, :show ]
end
