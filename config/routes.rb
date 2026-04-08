Rails.application.routes.draw do
  devise_for :admin_users, ActiveAdmin::Devise.config
  ActiveAdmin.routes(self)
  
  # Root
  root "home#index"

  # Locale switching
  get "locale/switch/:locale", to: "locale#switch", as: :switch_locale

  # Main pages - PASYAKIN SYSTEM sections
  get "via", to: "via#index", as: :via
  get "arte", to: "home#arte", as: :arte
  get "collecta", to: "home#collecta", as: :collecta
  get "probatum", to: "home#probatum", as: :probatum
  
  get "about", to: "home#about", as: :about
  get "contact", to: "home#contact", as: :contact

  # Registry - allow dots and dashes in slug
  resources :registry, only: [:index, :show], param: :slug, constraints: { slug: /[A-Za-z0-9.\-_]+/ }

  # Trace verification
  get "trace", to: "trace#show", as: :trace
  get "trace/:index", to: "trace#verify", as: :trace_verify, constraints: { index: /[A-Za-z0-9.\-_]+/ }
  get "trace/:index/certificate", to: "trace#download_certificate", as: :download_certificate_trace, constraints: { index: /[A-Za-z0-9.\-_]+/ }

  # Masters
  namespace :masters do
    get "objects/new"
    get "objects/create"
    get "objects/edit"
    get "objects/update"
    get "dashboard/index"
    get "login", to: "sessions#new"
    post "login", to: "sessions#create"
    get "logout", to: "sessions#destroy"
    get "dashboard", to: "dashboard#index"
    resources :objects, only: [:new, :create, :edit, :update]
  end

  # Admin Dashboard
  namespace :admin do
    get "dashboard", to: "dashboard#index"
    post "masters/create", to: "dashboard#create_master"
    post "masters/:id/delete", to: "dashboard#delete_master"
    post "objects/:id/approve", to: "dashboard#approve_object"
    post "objects/:id/reject", to: "dashboard#reject_object"
    post "objects/:id/reset", to: "dashboard#reset_object"
    post "objects/:id/delete", to: "dashboard#delete_object"
  end

  # API for trace verification
  namespace :api do
    get "trace", to: "trace#show"
    get "trace.:format", to: "trace#show"
  end

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check
end
