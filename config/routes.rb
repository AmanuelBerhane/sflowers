Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  root "storefront#index"

  get "locale/:locale", to: "locales#update", as: :switch_locale

  resources :orders, only: [ :create, :show ]

  namespace :admin do
    get "login", to: "sessions#new"
    post "login", to: "sessions#create"
    delete "logout", to: "sessions#destroy"

    root to: "dashboard#index"
    resource :store_setting, only: [ :edit, :update ] do
      delete "shop_photos/:attachment_id", action: :remove_shop_photo, as: :remove_shop_photo
    end
    resources :portfolio_items, except: [ :show ]
    resources :packages, except: [ :show ]
    resources :admin_users, only: [ :index, :new, :create, :destroy ]
    resources :orders, only: [ :index, :show, :update, :destroy ] do
      member do
        patch :verify_payment
        patch :reject_payment
        patch :attach_receipt
      end
    end
  end
end
