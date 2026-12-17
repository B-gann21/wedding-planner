Rails.application.routes.draw do
  root "wedding_posts#show"
  get "sign_up", to: "registrations#new"
  post "sign_up", to: "registrations#create"
  get "sign_in", to: "sessions#new"
  post "sign_in", to: "sessions#create"
  delete "sign_out", to: "sessions#destroy"
  resource :wedding_post, only: %i[show new create edit update destroy] do
    get "calendar/:event", action: :calendar, as: :calendar
  end
  resources :users, except: :show
  get "up" => "rails/health#show", as: :rails_health_check
end
