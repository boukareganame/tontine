Rails.application.routes.draw do
  devise_for :users

  root "pages#home"
  get "/dashboard", to: "pages#dashboard", as: :dashboard

  resources :tontines do
    member do
      get :members
      get :schedule
      post :schedule, action: :save_schedule, as: :save_schedule
      patch :activate
      patch :close
    end

    resources :invitations, only: %i[create destroy]
    resources :memberships, only: :destroy
    resources :contributions, only: %i[index new create show] do
      member do
        patch :confirm
        patch :reject
      end
    end
    resources :distributions, only: [] do
      patch :distribute, on: :member
    end
  end

  # Acceptation d'une invitation par son jeton (page de présentation puis action explicite)
  get "/invitations/:token", to: "invitations#show", as: :invitation
  post "/invitations/:token/accept", to: "invitations#accept", as: :accept_invitation

  get "up" => "rails/health#show", as: :rails_health_check
end
