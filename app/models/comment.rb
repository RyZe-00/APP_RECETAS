# frozen_string_literal: true

# Modelo que representa los comentarios de los usuarios en recetas.
class Comment < ApplicationRecord
  belongs_to :recipe
  belongs_to :user
end
