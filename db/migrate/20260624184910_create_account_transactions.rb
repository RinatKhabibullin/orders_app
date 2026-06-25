class CreateAccountTransactions < ActiveRecord::Migration[8.0]
  def change
    create_table :account_transactions do |t|
      t.references :account, null: false, foreign_key: true
      t.references :order, null: false, foreign_key: true
      t.references(
        :reversed_charge,
        null: true,
        foreign_key: { to_table: :account_transactions }
      )
      t.bigint :amount_cents, null: false
      t.string :kind, null: false

      t.timestamps
    end

    add_index :account_transactions, [ :order_id, :kind ], unique: true
  end
end
