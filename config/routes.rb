Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      post "auth/signin", to: "auth#signin"
      get "auth/me", to: "auth#me"
      get "content", to: "contents#public_index"
      resources :contents, only: :create
      put "contents/:id", to: "contents#update"
      delete "contents/:id", to: "contents#destroy"
      post "users/signup", to: "users#signup"
    end
  end

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"
end
