
Rails.application.routes.draw do

  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api do
    namespace :v1 do

      get "health", to: "health#show"

      # Authentication routes
      post "register", to: "registrations#create"
      post "login", to: "sessions#create"
      delete "logout", to: "sessions#destroy"

      # User routes
      get "me", to: "users#me"
      patch "profile", to: "users#update"
      patch "change_password", to: "users#change_password"

      # Password reset routes
      post "forgot_password", to: "password_resets#create"
      patch "reset_password", to: "password_resets#update"

      # Citizen Issue routes
      resources :issues, only: [:create, :index, :show]

      # Department Manager issue routes.
        namespace :manager do
        resources :issues, only: [:index, :show, :update]
        resources :staff, only: [:index, :create, :update]
        end

      # Department Staff issue routes.
        namespace :staff do
        resources :issues, only: [:index, :show, :update]
        end

      # Admin routes
        namespace :admin do
        resources :users, only: [:create, :index]
        resources :departments, only: [:create, :index, :show, :update, :destroy]

      # Allows admin to view and update reported issues.
      resources :issues, only: [:index, :show, :update]
      end

    end
  end

end
