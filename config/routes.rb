Rails.application.routes.draw do
  devise_for :users, controllers: {
    sessions: "users/sessions",
    registrations: "users/registrations",
    passwords: "users/passwords"
  }

  resources :recipes, path: "restaurant" do
    member do
      put "like", to: "recipes#upvote"
      post "check-in", to: "visits#create", as: :check_in
    end
    resources :comments, only: :create
  end

  get "passport", to: "passports#show"
  get "leaderboard", to: "leaderboards#show"
  get "rankings", to: "rankings#show"

  resource :profile, only: %i[edit update]
  get "hunters/:username", to: "profiles#show", as: :hunter, constraints: { username: %r{[^/]+} }

  # Health check for load balancers / uptime monitors.
  get "up" => "rails/health#show", as: :rails_health_check

  root "static_pages#index"
end
