Rails.application.routes.draw do
  root "wedding_posts#index"
  get "sign_up", to: "registrations#new"
  post "sign_up", to: "registrations#create"
  get "sign_in", to: "sessions#new"
  post "sign_in", to: "sessions#create"
  delete "sign_out", to: "sessions#destroy"
  resources :wedding_posts, except: :show do
    get "calendar/:event", action: :calendar, as: :calendar, on: :member
  end
  resources :users, except: :show
  get "up" => "rails/health#show", as: :rails_health_check
end
