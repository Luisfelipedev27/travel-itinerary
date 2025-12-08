Rails.application.routes.draw do
  root "trips#index"

  resources :trips, only: [:index, :create]

  get "up" => "rails/health#show", as: :rails_health_check
end
