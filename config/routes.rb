require "sidekiq/web"

Rails.application.routes.draw do
  get "dashboard/index"
  devise_for :users, controllers: { registrations: "users/registrations", sessions: "users/sessions", omniauth_callbacks: "users/omniauth_callbacks"  }

  resources :study_groups do
    resources :memberships, only: [ :create, :destroy ]
    resources :topics do
      resources :messages, only: [ :create ]
      resources :files, only: [ :index ]
    end
    get "files", to: "files#study_group_files", as: :all_files
  end

  get "join/:code", to: "invites#show", as: :join_invite
  resources :summaries, only: [ :index, :show ]

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "dashboard#index"
  mount ActionCable.server => "/cable"
  mount Sidekiq::Web => "/sidekiq"
end
