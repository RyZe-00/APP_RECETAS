# frozen_string_literal: true

# Modelo de usuarios registrados y datos de perfil.
class User < ApplicationRecord
  has_many :recipes, dependent: :destroy
  has_many :favorites, dependent: :destroy
  has_many :favorite_recipes, through: :favorites, source: :recipe
  has_many :comments, dependent: :destroy

  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  before_validation :asignar_nombre_por_defecto, on: :create

  validates :nombre_completo, presence: true, length: { minimum: 2, maximum: 80 }
  validates :biografia, length: { maximum: 500 }, allow_blank: true
  validates :telefono, length: { maximum: 20 }, allow_blank: true

  def nombre_mostrar
    nombre_completo.presence || email.to_s.split('@').first
  end

  private

  def asignar_nombre_por_defecto
    return if nombre_completo.present? || email.blank?

    self.nombre_completo = email.split('@').first.first(80)
  end
end
