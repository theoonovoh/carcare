Rails.application.routes.draw do
  root 'dashboard#index'
  
  devise_for :users
  
  resources :vehicles do
    member do
      patch :update_mileage
    end
    resources :maintenance_records
    resources :reminders do
      member do
        patch :dismiss
      end
    end
  end
  
  get 'dashboard', to: 'dashboard#index'
  
  # Sidekiq web UI routes (admin only)
  require 'sidekiq/web'
  authenticate :user, lambda { |u| u.admin? } do
    mount Sidekiq::Web => '/sidekiq'
  end
end