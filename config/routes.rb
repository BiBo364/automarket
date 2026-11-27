require "sidekiq/web"

Rails.application.routes.draw do
  devise_for :users, controllers: { registrations: "users/registrations" }

  root "home#index"

  resources :listings do
    resources :inquiries, only: :create
    resource :favorite, only: %i[create destroy]
    resources :payments, only: :create
    resources :photos, only: :destroy, controller: "listing_photos"
  end
  resources :favorites, only: :index

  get "payments/success", to: "payments#success", as: :payment_success
  get "payments/cancel", to: "payments#cancel", as: :payment_cancel
  post "webhooks/stripe", to: "webhooks/stripe#create", as: :stripe_webhook

  namespace :dealer do
    get "dashboard", to: "dashboard#show"
    resources :inquiries, only: :update
  end

  namespace :admin do
    root "dashboard#show"
    resources :users, only: %i[index update]
    resources :listings, only: %i[index update destroy]
    # Sidekiq dashboard (queues, retries, failed jobs) — admins only.
    authenticate :user, ->(user) { user.admin? } do
      mount Sidekiq::Web => "/sidekiq"
    end
  end

  namespace :api, defaults: { format: :json } do
    namespace :v1 do
      resources :listings, only: %i[index show]
      resources :makes, only: :index
    end
  end

  get "sitemap.xml", to: "sitemaps#show", defaults: { format: :xml }, as: :sitemap
  get "robots.txt", to: "sitemaps#robots", defaults: { format: :text }, as: :robots
  get "up" => "rails/health#show", as: :rails_health_check
end
