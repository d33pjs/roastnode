Rails.application.routes.draw do
  resource :session
  resource :passkey_session, only: :create, path: "session/passkey" do
    post :options
  end
  resource :passkey_second_factor, only: %i[show create], path: "session/passkey_second_factor" do
    post :options
  end
  resources :passwords, param: :token
  resource :first_user_setup, path: "setup/first_user", only: %i[new create]
  resource :password_change, only: %i[edit update]
  resources :passkey_credentials, only: %i[create update destroy] do
    post :options, on: :collection
    patch :second_factor, on: :collection
  end

  root "home#index"
  get "dashboard" => "home#dashboard", as: :dashboard
  get "api/v1/homepage/summary" => "api/v1/homepage_summaries#show", format: false
  get "activity" => "activity#index", as: :activity
  get "instance_admin" => "instance_admin#index", as: :instance_admin
  namespace :instance_admin, path: "instance_admin" do
    resources :backup_profiles, only: %i[create update] do
      post :run, on: :member
    end
    resources :household_invites, only: :create do
      post :resend, on: :member
      post :reinvite, on: :member
      patch :revoke, on: :member
    end
  end
  resource :profile, only: %i[edit update]
  resource :workspace, only: %i[edit update destroy] do
    patch :transfer_ownership
  end
  resource :public_bean_collection, only: %i[edit update] do
    get :preview
  end
  resource :workspace_onboarding, only: %i[new create]
  resources :workspaces, only: [] do
    patch :switch, on: :member
  end
  resources :memberships, only: %i[index update destroy]
  resources :workspace_invites, only: %i[index create show], param: :token do
    post :accept, on: :member
    post :resend, on: :member
    post :reinvite, on: :member
    post :signup, on: :member
    patch :revoke, on: :member
  end
  resources :household_invites, only: :show, param: :token do
    post :accept, on: :member
    post :signup, on: :member
  end
  get "gear" => "gear#index", as: :gear
  resource :bean_link_import, path: BeanImportTemplate::PATH, only: %i[new show create]
  resource :bean_import_link, path: "bean-import-link", only: %i[new create]
  resources :beans, only: %i[index new create show edit update destroy] do
    get :roaster_suggestions, on: :collection
    get :coffee_history_suggestions, on: :collection
    patch :finish, on: :member
    get :finish, on: :member
    patch :close, on: :member
    patch :open_bag, on: :member
    patch :reopen, on: :member
    patch :rating, on: :member
    post :duplicate, on: :member
    resources :inventory_adjustments, only: %i[new create]
    resource :group_link, only: :update, controller: "bean_group_links"
    resource :public_bean_share, only: %i[new create edit update destroy]
  end
  resources :equipment, only: %i[index new create show edit update destroy] do
    patch :archive, on: :member
    patch :reopen, on: :member
  end
  resources :equipment_events, only: %i[new create show edit update destroy]
  resources :preparation_tools, only: %i[index new create show edit update destroy] do
    patch :archive, on: :member
    patch :reopen, on: :member
  end
  get "coffees" => "brews#index", as: :coffees
  resources :grinder_uses, only: :create
  resources :brews, only: %i[index new create show edit update destroy] do
    get :grinder_history, on: :collection
    patch :taste, on: :member
    patch :serving, on: :member
    resource :public_brew_share, only: %i[new create edit update destroy]
  end
  resources :external_coffees, only: %i[index new create show edit update destroy] do
    get :drink_type_suggestions, on: :collection
    get :place_name_suggestions, on: :collection
  end
  resources :recipes do
    get :log, on: :member
    get :export, on: :member
    post :import, on: :collection
    resource :public_recipe_share, only: %i[new create edit update destroy]
  end
  get "s/:token" => "public_brew_pages#show", as: :public_brew_page
  post "s/:token/password" => "public_brew_pages#unlock", as: :unlock_public_brew_page
  get "s/:token/media/:media_id" => "public_brew_media#show", as: :public_brew_media
  get "l/:token" => "public_bean_collection_pages#show", as: :public_bean_collection_page
  get "b/:token" => "public_bean_pages#show", as: :public_bean_page
  post "b/:token/password" => "public_bean_pages#unlock", as: :unlock_public_bean_page
  get "b/:token/media/:media_id" => "public_bean_media#show", as: :public_bean_media
  get "r/:token" => "public_recipe_pages#show", as: :public_recipe_page
  post "r/:token/password" => "public_recipe_pages#unlock", as: :unlock_public_recipe_page
  get "r/:token/media/:media_id" => "public_recipe_media#show", as: :public_recipe_media
  get "c/:token" => "public_cupping_requests#show", as: :public_cupping_request
  patch "c/:token/feedback" => "public_cupping_requests#update", as: :public_cupping_feedback
  get "c/:token/media/:media_id" => "public_cupping_media#show", as: :public_cupping_media
  get "statistics" => "statistics#index", as: :statistics
  resources :media_attachments, only: %i[show destroy] do
    match :crop, on: :member, via: %i[get patch]
    get :download, on: :member
    patch :primary, on: :member
  end
  resource :workspace_export, only: :show
  get "workspace_export/beans.csv" => "workspace_exports#beans", as: :workspace_export_beans
  get "workspace_export/brews.csv" => "workspace_exports#brews", as: :workspace_export_brews
  get "workspace_export/external_coffees.csv" => "workspace_exports#external_coffees", as: :workspace_export_external_coffees
  get "workspace_export/media.zip" => "workspace_exports#media", as: :workspace_export_media
  resources :beanconqueror_imports, only: %i[new create show]

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end
