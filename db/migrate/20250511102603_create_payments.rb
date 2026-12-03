## Migration pour la table des paiements
class CreatePayments < ActiveRecord::Migration[6.1]
  def change
    create_table :payments do |t|
      t.references :user, null: false, foreign_key: true
      t.references :contribution, foreign_key: true
      t.decimal :amount, precision: 10, scale: 2, null: false
      t.integer :payment_method, null: false
      t.string :transaction_id
      t.integer :status, default: 0
      t.string :error_message
      t.datetime :completed_at

      t.timestamps
    end
    add_index :payments, :transaction_id, unique: true
  end
end
