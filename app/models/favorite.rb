# frozen_string_literal: true

# Modelo que relaciona a los usuarios con sus recetas favoritas.
class Favorite < ApplicationRecord
  belongs_to :user
  belongs_to :recipe

  validates :user_id, uniqueness: { scope: :recipe_id, message: 'ya guardó esta receta en favoritos' }
end
