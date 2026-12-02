# frozen_string_literal: true

# Controlador encargado de crear y eliminar comentarios en las recetas.
class CommentsController < ApplicationController
  before_action :authenticate_user!

  def create
    @recipe = Recipe.find(params[:recipe_id])
    @comment = @recipe.comments.build(comment_params.merge(user: current_user))

    if @comment.save
      redirect_to @recipe, notice: 'Comentario agregado correctamente.'
    else
      render_comentario_invalido
    end
  end

  def destroy
    @comment = Comment.find(params[:id])
    recipe = @comment.recipe

    if current_user == @comment.user
      @comment.destroy
      redirect_to recipe, notice: 'Comentario eliminado correctamente.'
    else
      redirect_to recipe, alert: 'No tienes permiso para eliminar este comentario.'
    end
  end

  private

  def render_comentario_invalido
    @comments = @recipe.comments.includes(:user).order(created_at: :desc)
    flash.now[:alert] = 'El comentario no puede estar vacío.'
    render 'recipes/show', status: :unprocessable_entity
  end

  def comment_params
    params.require(:comment).permit(:body)
  end
end
