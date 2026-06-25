class CreateOrders < ActiveRecord::Migration[8.0]
  def change
    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true
      t.bigint :amount_cents, null: false
      t.string :aasm_state, null: false, default: "created", index: true

      t.timestamps
    end
  end
end
