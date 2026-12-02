Rails.application.routes.draw do
  devise_for :users
  root "recipes#index"

  resources :comments

  resources :recipes do
    member do
      post :toggle_favorite
      get :toggle_favorite
    end
    resources :comments, only: %i[create destroy]
  end
end
