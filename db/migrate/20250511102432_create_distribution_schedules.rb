## Migration pour la table des planifications de distribution
class CreateDistributionSchedules < ActiveRecord::Migration[6.1]
  def change
    create_table :distribution_schedules do |t|
      t.references :tontine, null: false, foreign_key: true
      t.references :beneficiary, null: false, foreign_key: { to_table: :users }
      t.integer :cycle_number, null: false
      t.date :scheduled_date, null: false
      t.decimal :amount, precision: 10, scale: 2, null: false
      t.integer :status, default: 0
      t.datetime :distributed_at

      t.timestamps
    end
    add_index :distribution_schedules, [ :tontine_id, :cycle_number ], unique: true
  end
end
