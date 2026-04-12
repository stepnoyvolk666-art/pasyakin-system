Rails.application.routes.draw do
  # Admin Dashboard — BEFORE ActiveAdmin to avoid route conflicts
  get "admin", to: redirect("/admin/dashboard")
  get "admin/dashboard", to: "admin_panel#index", as: :admin_dashboard
  post "admin/masters/create", to: "admin_panel#create_master", as: :admin_masters_create
  post "admin/masters/:id/delete", to: "admin_panel#delete_master", as: :admin_masters_delete
  post "admin/admins/create", to: "admin_panel#create_admin", as: :admin_create
  post "admin/admins/:id/delete", to: "admin_panel#delete_admin", as: :admin_delete
  post "admin/objects/:id/approve", to: "admin_panel#approve_object", as: :approve_admin_object
  post "admin/objects/:id/reject", to: "admin_panel#reject_object", as: :reject_admin_object
  post "admin/objects/:id/reset", to: "admin_panel#reset_object", as: :reset_admin_object
  post "admin/objects/:id/delete", to: "admin_panel#delete_object", as: :delete_admin_object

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
    get "login", to: "sessions#new"
    post "login", to: "sessions#create"
    get "logout", to: "sessions#destroy"
    get "dashboard", to: "dashboard#index"
    resources :objects, only: [:new, :create, :edit, :update], constraints: { id: /[A-Za-z0-9.\-_]+/ }
    delete "objects/photo/:id", to: "objects#delete_photo", as: :delete_object_photo
  end

  # API for trace verification
  namespace :api do
    get "trace", to: "trace#show"
    get "trace.:format", to: "trace#show"
  end

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

  # Active Storage routes (for direct uploads)
  mount ActiveStorage::Engine => "/rails/active_storage"
end
