class ActualizarPerfilYUnicidadFavoritos < ActiveRecord::Migration[7.0]
  def up
    # 1. Agregar columnas de perfil a USERS (Incidencia #10)
    add_column :users, :nombre_completo, :string, limit: 80
    add_column :users, :biografia, :text
    add_column :users, :telefono, :string, limit: 20

    # Poblar nombre_completo inicial para usuarios existentes (texto antes del @)
    User.reset_column_information
    User.find_each do |user|
      next if user.nombre_completo.present?

      nombre_inicial = user.email.to_s.split("@").first.presence || "Usuario"
      user.update_column(:nombre_completo, nombre_inicial.first(80))
    end

    # Activar restricción NOT NULL
    change_column_null :users, :nombre_completo, false

    # 2. Limpiar posibles favoritos duplicados conservando el registro más antiguo (Incidencia #8)
    Favorite.reset_column_information
    duplicados = Favorite.group(:user_id, :recipe_id).having("COUNT(*) > 1").pluck(:user_id, :recipe_id)
    duplicados.each do |uid, rid|
      ids = Favorite.where(user_id: uid, recipe_id: rid).order(:id).pluck(:id)
      Favorite.where(id: ids.drop(1)).delete_all
    end

    # Crear índice único compuesto en FAVORITES
    add_index :favorites, %i[user_id recipe_id], unique: true, name: "index_favorites_on_user_id_and_recipe_id"
  end

  def down
    remove_index :favorites, name: "index_favorites_on_user_id_and_recipe_id"
    remove_column :users, :telefono
    remove_column :users, :biografia
    remove_column :users, :nombre_completo
  end
end
