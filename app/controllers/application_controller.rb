# frozen_string_literal: true

# Controlador base de la aplicacion MiReceta.
class ApplicationController < ActionController::Base
  before_action :configure_permitted_parameters, if: :devise_controller?
  rescue_from ActiveRecord::RecordNotFound, with: :record_not_found

  protected

  def configure_permitted_parameters
    permitted_keys = %i[nombre_completo biografia telefono]
    devise_parameter_sanitizer.permit(:sign_up, keys: permitted_keys)
    devise_parameter_sanitizer.permit(:account_update, keys: permitted_keys)
  end

  private

  def record_not_found
    redirect_to recipes_path, alert: 'Registro no encontrado.'
  end
end
