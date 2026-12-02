# frozen_string_literal: true

# Controlador encargado de la gestion CRUD de recetas.
class RecipesController < ApplicationController
  before_action :authenticate_user!, only: %i[new edit create update destroy]
  before_action :set_recipe, only: %i[show edit update destroy]
  before_action :authorize_owner!, only: %i[edit update destroy]

  def index
    @q = Recipe.ransack(params[:q])
    @recipes = @q.result(distinct: true)
                 .includes(:user, :favorites, :tags, image_attachment: :blob)
                 .order(created_at: :desc)
  end

  def show
    @comments = @recipe.comments.includes(:user).order(created_at: :desc)
  end

  def new
    @recipe = current_user.recipes.build
  end

  def edit
    # Renderiza el formulario usando @recipe cargado por set_recipe.
  end

  def create
    @recipe = current_user.recipes.build(recipe_params)
    asignar_etiquetas(@recipe)

    if @recipe.save
      redirect_to @recipe, notice: 'Receta creada correctamente.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    asignar_etiquetas(@recipe)

    if @recipe.update(recipe_params)
      redirect_to @recipe, notice: 'Receta actualizada correctamente.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @recipe.destroy
    redirect_to recipes_url, notice: 'Receta eliminada correctamente.'
  end

  private

  def set_recipe
    @recipe = Recipe.find(params[:id])
  end

  def authorize_owner!
    return if current_user == @recipe.user

    redirect_to @recipe, alert: 'No tienes permiso para modificar esta receta.'
  end

  def asignar_etiquetas(recipe)
    return if params.dig(:recipe, :tag_list).nil?

    recipe.tag_list = params[:recipe][:tag_list]
  end

  def recipe_params
    params.require(:recipe).permit(:title, :ingredients, :instructions, :image)
  end
end
