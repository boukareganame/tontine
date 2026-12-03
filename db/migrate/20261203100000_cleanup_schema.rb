class CleanupSchema < ActiveRecord::Migration[8.0]
  def change
    # Résidu d'un générateur Devise lancé par erreur
    drop_table :installs do |t|
      t.string :email, null: false, default: ""
      t.string :encrypted_password, null: false, default: ""
      t.string :reset_password_token
      t.datetime :reset_password_sent_at
      t.datetime :remember_created_at
      t.timestamps
      t.index :email, unique: true
      t.index :reset_password_token, unique: true
    end

    # La date de fin est calculée à l'activation (un tour par membre)
    change_column_null :tontines, :end_date, true

    # Un même e-mail peut être réinvité après refus/expiration, mais une seule invitation en attente à la fois
    add_index :invitations, %i[tontine_id email], where: "status = 0", unique: true, name: "index_pending_invitations_on_tontine_and_email"
  end
end
