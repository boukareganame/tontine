## Migration pour la table des invitations
class CreateInvitations < ActiveRecord::Migration[6.1]
  def change
    create_table :invitations do |t|
      t.references :tontine, null: false, foreign_key: true
      t.references :sender, null: false, foreign_key: { to_table: :users }
      t.string :email, null: false
      t.string :token, null: false
      t.integer :status, default: 0
      t.datetime :accepted_at
      t.datetime :expires_at

      t.timestamps
    end
    add_index :invitations, :token, unique: true
  end
end
