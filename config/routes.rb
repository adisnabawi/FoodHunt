Rails.application.routes.draw do
  devise_for :users

  resources :recipes, path: "restaurant" do
    member do
      put "like", to: "recipes#upvote"
    end
    resources :comments, only: :create
  end

  # Health check for load balancers / uptime monitors.
  get "up" => "rails/health#show", as: :rails_health_check

  root "static_pages#index"
end
