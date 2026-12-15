Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check
  get "/health", to: "health#show"

  namespace :api do
    namespace :v1 do
      post "auth/register", to: "auth#register"
      post "auth/login", to: "auth#login"
      get "auth/me", to: "auth#me"

      resources :workspaces, only: [] do
        get :billing, to: "billing#show"
        resources :api_keys, only: %i[index create destroy]
        resources :alert_channels, only: %i[index create destroy]
        resources :endpoints, only: %i[index show create update destroy]
        resources :events, only: %i[index show] do
          member do
            post :replay
          end
        end
      end
    end
  end

  namespace :v1 do
    post "ingest/:ingest_token", to: "ingest#create"
    post "billing/webhook", to: "billing_webhooks#create"
  end

  # Defines the root path route ("/")
  # root "posts#index"
end
