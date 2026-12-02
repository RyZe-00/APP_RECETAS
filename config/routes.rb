# frozen_string_literal: true

Rails.application.routes.draw do
  devise_for :users
  root 'recipes#index'

  get 'mis_favoritos', to: 'favorites#index', as: :mis_favoritos

  resources :comments

  resources :recipes do
    member do
      post :toggle_favorite, to: 'favorites#toggle'
    end
    resources :comments, only: %i[create destroy]
  end
end
