class RemovePasswordDigestFromUsers < ActiveRecord::Migration[7.0] # Assurez-vous que la version de Rails est correcte
  def change
    remove_column :users, :password_digest, :string # Spécifiez le type de la colonne
  end
end
