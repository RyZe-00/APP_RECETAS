# frozen_string_literal: true

# Modelo principal para almacenar y buscar recetas culinarias.
class Recipe < ApplicationRecord
  belongs_to :user
  has_many :favorites, dependent: :destroy
  has_many :favorited_by, through: :favorites, source: :user
  has_many :comments, dependent: :destroy
  acts_as_taggable_on :tags
  has_one_attached :image

  validates :title, :ingredients, :instructions, presence: true

  def self.ransackable_attributes(_auth_object = nil)
    %w[title ingredients instructions]
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[tags taggings user]
  end

  def self.search(params)
    return all if params[:q].blank?

    ransack(params[:q]).result
  end
end
