class CreateAccounts < ActiveRecord::Migration[8.0]
  def change
    create_table :accounts do |t|
      t.references :user, null: false, foreign_key: true, index: { unique: true }
      t.bigint :balance_cents, null: false, default: 0

      t.timestamps
    end
  end
end
