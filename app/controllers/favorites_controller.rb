class FavoritesController < ApplicationController
  before_action :authenticate_user!

  def index
    @favorite_recipes = current_user.favorite_recipes
                                    .includes(:user, :favorites, :tags, image_attachment: :blob)
                                    .order("favorites.created_at DESC")
  end

  def toggle
    @recipe = Recipe.find(params[:id])
    favorite = current_user.favorites.find_by(recipe: @recipe)

    if favorite
      favorite.destroy
      @mensaje = "Receta eliminada de tus favoritos."
    else
      crear_favorito_seguro(@recipe)
      @mensaje = "Receta guardada en tus favoritos."
    end

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_back fallback_location: @recipe, notice: @mensaje }
    end
  end

  private

  def crear_favorito_seguro(recipe)
    current_user.favorites.find_or_create_by!(recipe: recipe)
  rescue ActiveRecord::RecordNotUnique, ActiveRecord::RecordInvalid
    current_user.favorites.find_by(recipe: recipe)
  end
end
