Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  root "orders#index"
  resources :orders, only: [:index, :update]
end
