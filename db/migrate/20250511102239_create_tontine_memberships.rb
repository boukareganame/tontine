## Migration pour la table des adhésions aux tontines
class CreateTontineMemberships < ActiveRecord::Migration[6.1]
  def change
    create_table :tontine_memberships do |t|
      t.references :user, null: false, foreign_key: true
      t.references :tontine, null: false, foreign_key: true
      t.boolean :received_fund, default: false
      t.boolean :active, default: true

      t.timestamps
    end
    add_index :tontine_memberships, [ :user_id, :tontine_id ], unique: true
  end
end
