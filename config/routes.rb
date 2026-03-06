Rails.application.routes.draw do
  resources :activities
  devise_for :users

  namespace :settings do
    root to: "extensions#index"
    resources :senses, only: %i[index new create edit update destroy]
    resources :extensions, only: %i[index new create edit update destroy]
    resources :impacts, only: %i[create update destroy]
  end
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  authenticated :user do
    root to: "dashboard#index", as: :authenticated_root
  end

  unauthenticated do
    root to: "public/pages#home", as: :unauthenticated_root
  end

  namespace :public do
    resource :pages, only: [] do
      get :home
      get :about
    end
  end

  authenticate :user do
    get "dashboard" => "dashboard#index", as: :dashboard
    get "dashboard/timeline" => "dashboard#timeline", as: :dashboard_timeline
  end
end
