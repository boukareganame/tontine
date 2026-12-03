## Migration pour la table des tontines
class CreateTontines < ActiveRecord::Migration[6.1]
  def change
    create_table :tontines do |t|
      t.string :name, null: false
      t.text :description
      t.decimal :contribution_amount, precision: 10, scale: 2, null: false
      t.string :frequency, null: false
      t.date :start_date, null: false
      t.date :end_date, null: false
      t.integer :status, default: 0
      t.references :owner, null: false, foreign_key: { to_table: :users }

      t.timestamps
    end
  end
end
