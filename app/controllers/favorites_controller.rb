# frozen_string_literal: true

# Controlador encargado de listar y alternar las recetas favoritas del usuario.
class FavoritesController < ApplicationController
  before_action :authenticate_user!

  def index
    @favorite_recipes = current_user.favorite_recipes
                                    .includes(:user, :favorites, :tags, image_attachment: :blob)
                                    .order('favorites.created_at DESC')
  end

  def toggle
    @recipe = Recipe.find(params[:id])
    @mensaje = alternar_favorito(@recipe)

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_back fallback_location: @recipe, notice: @mensaje }
    end
  end

  private

  def alternar_favorito(recipe)
    favorite = current_user.favorites.find_by(recipe:)
    if favorite
      favorite.destroy
      'Receta eliminada de tus favoritos.'
    else
      crear_favorito_seguro(recipe)
      'Receta guardada en tus favoritos.'
    end
  end

  def crear_favorito_seguro(recipe)
    current_user.favorites.find_or_create_by!(recipe:)
  rescue ActiveRecord::RecordNotUnique, ActiveRecord::RecordInvalid
    current_user.favorites.find_by(recipe:)
  end
end
