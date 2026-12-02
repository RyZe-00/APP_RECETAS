# frozen_string_literal: true

require 'test_helper'

class MantenimientoMirecetaTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.create!(
      email: 'prueba_mant@unas.edu.pe',
      password: 'password123',
      password_confirmation: 'password123',
      nombre_completo: 'Oliver Santos'
    )
    @otro_user = User.create!(
      email: 'otro@unas.edu.pe',
      password: 'password123',
      password_confirmation: 'password123',
      nombre_completo: 'Usuario Dos'
    )
    @recipe = Recipe.create!(
      title: 'Causa Limena',
      ingredients: 'Papa amarilla, limon, aji amarillo, pollo',
      instructions: 'Sancochar, prensar y armar capas',
      user: @otro_user
    )
  end

  test 'CP-02 y CP-03 formularios de login y registro cargan con Bootstrap y nombre MiReceta' do
    get new_user_session_path
    assert_response :success
    assert_includes response.body, 'MiReceta'
    assert_includes response.body, 'Iniciar sesión'

    get new_user_registration_path
    assert_response :success
    assert_includes response.body, 'Crear cuenta'
  end

  test 'CP-04 pagina principal y enlace Home funcionan correctamente' do
    get root_path
    assert_response :success
    assert_includes response.body, 'Catálogo de Recetas'
    assert_includes response.body, @recipe.title
  end

  test 'CP-07 detalle de receta muestra nombre completo del autor y boton de imprimir' do
    get recipe_path(@recipe)
    assert_response :success
    assert_includes response.body, 'Usuario Dos'
    assert_not_includes response.body, 'otro@unas.edu.pe'
    assert_includes response.body, 'Imprimir receta'
  end

  test 'CP-08 y CP-10 estrella de favoritos alterna sin duplicados y aparece en Mis Favoritos' do
    post user_session_path, params: { user: { email: @user.email, password: 'password123' } }
    follow_redirect!

    post toggle_favorite_recipe_path(@recipe)
    assert_equal 1, @user.favorites.where(recipe: @recipe).count

    duplicado = Favorite.new(user: @user, recipe: @recipe)
    assert_not duplicado.valid?

    get mis_favoritos_path
    assert_response :success
    assert_includes response.body, 'Mis Recetas Guardadas'
    assert_includes response.body, @recipe.title

    post toggle_favorite_recipe_path(@recipe)
    assert_equal 0, @user.favorites.where(recipe: @recipe).count
  end

  test 'CP-09 edicion de perfil actualiza datos permitidos' do
    post user_session_path, params: { user: { email: @user.email, password: 'password123' } }
    follow_redirect!

    put user_registration_path, params: {
      user: {
        nombre_completo: 'Oliver Santos Actualizado',
        telefono: '987654321',
        biografia: 'Amante de la cocina peruana',
        current_password: 'password123'
      }
    }
    @user.reload
    assert_equal 'Oliver Santos Actualizado', @user.nombre_completo
    assert_equal '987654321', @user.telefono
  end
end
