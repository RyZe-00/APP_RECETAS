Rails.application.routes.draw do
  resources :comments
  devise_for :users
  resources :recipes
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html
  # Defines the root path route ("/")
  # root "articles#index"
  root 'recipes#index'

  resources :recipes do
    post 'toggle_favorite', on: :member
    get 'toggle_favorite', on: :member  # Agrega esta línea
  end

  resources :recipes do
    resources :comments, only: [:create, :destroy]
  end

end
