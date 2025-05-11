# 4. Routes (config/routes.rb)
Rails.application.routes.draw do
  devise_for :users, controllers: { registrations: 'users/registrations' }
  devise_for :installs
  # Pages statiques
  root 'pages#home'
  get '/about', to: 'pages#about'
  get '/contact', to: 'pages#contact'
  get '/dashboard', to: 'pages#dashboard'
  
  # Sessions
  get '/login', to: 'sessions#new'
  post '/login', to: 'sessions#create'
  delete '/logout', to: 'sessions#destroy'
  
  # Utilisateurs
  resources :users, except: [:index, :destroy]
  
  # Tontines et ressources associées
  resources :tontines do
    member do
      get 'manage_members'
      patch 'activate'
      get 'schedule_distribution'
      post 'create_distribution'
    end
    
    resources :contributions, only: [:new, :create, :show] do
      member do
        patch 'confirm'
      end
    end
    
    resources :invitations, only: [:create]
  end
  
  # Acceptation des invitations
  get '/invitations/:token/accept', to: 'invitations#accept', as: 'accept_invitation'
end