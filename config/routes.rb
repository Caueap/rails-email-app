Rails.application.routes.draw do

  post '/auth/signup', to: 'auth#signup'
  post '/auth/login', to: 'auth#login'
  delete '/auth/logout', to: 'auth#logout'

  root "home#index"

  resources :newsletters do
    member do
      post :send_newsletter
      post :schedule
    end
  end

  # Subscription routes
  resources :subscriptions, only: [:create, :destroy]
  
  # Unsubscribe route
  get 'unsubscribe', to: 'subscriptions#unsubscribe'

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check
end
