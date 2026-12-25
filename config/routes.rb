Rails.application.routes.draw do
  devise_for :accounts, skip: :registrations, controllers: { sessions: "frontend/sessions" }
  devise_for :administrators

  root "frontend/home#index"
  get "inertia-example", to: "inertia_example#index"
  get "positions", to: "frontend/positions#index", as: :account_root
  get "positions/:id", to: "frontend/positions#show"
  post "positions/:id/analysis", to: "frontend/position_analyses#create"
  post "positions/:id/lists", to: "frontend/list_positions#add_to_lists", as: :position_lists

  scope module: :frontend do
    resource :settings, only: %i[show update] do
      get :logo, on: :member
    end

    resources :lists, only: %i[index show create update destroy] do
      resource :worksheet, only: :show, controller: :list_worksheets do
        get :branding
      end
      resources :positions, only: %i[update destroy], controller: :list_positions do
        post :batch, on: :collection
      end
    end
  end

  scope "api/v1", as: :api_v1 do
    get "me", to: "me#show"
    post "positions/:id/votes", to: "position_votes#create"
    resources :lists, only: %i[index show create update] do
      put :archive, on: :member
    end
  end

  scope "api/v1", module: :public, as: :api_v1 do
    get "positions", to: "positions#index"
    get "positions/:id", to: "positions#show"
    get "levels", to: "levels#index"
    get "levels/:level_id/positions", to: "level_positions#index"
    get "categories", to: "categories#index"
    get "categories/:category_id/subcategories", to: "category_subcategories#index"
    get "categories/:category_id/positions", to: "category_positions#index"
    get "categories/:category_id/subcategories/:subcategory_id/positions", to: "subcategory_positions#index"
    get "subcategories/:subcategory_id/positions", to: "subcategory_positions#index"
  end

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"

  match "*unmatched", to: ->(env) { Frontend::ErrorPages.new(Rails.public_path).not_found(env) }, via: :all, format: false
end
