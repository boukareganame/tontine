# Migration pour la table des contributions
class CreateContributions < ActiveRecord::Migration[6.1]
  def change
    create_table :contributions do |t|
      t.references :user, null: false, foreign_key: true
      t.references :tontine, null: false, foreign_key: true
      t.decimal :amount, precision: 10, scale: 2, null: false
      t.integer :cycle_number, null: false
      t.integer :status, default: 0
      t.datetime :confirmed_at

      t.timestamps
    end
    add_index :contributions, [ :user_id, :tontine_id, :cycle_number ], unique: true
  end
end
