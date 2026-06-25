class AccountTransaction < ApplicationRecord
  extend Enumerize

  belongs_to :account
  belongs_to :order
  belongs_to :reversed_charge,
             class_name: AccountTransaction.name,
             optional: true,
             inverse_of: :reversal

  has_one :reversal,
          class_name: AccountTransaction.name,
          foreign_key: :reversed_charge_id,
          dependent: :restrict_with_exception,
          inverse_of: :reversed_charge

  enumerize :kind, in: [ :charge, :reversal ], predicates: true, scope: :shallow

  validates :amount_cents, presence: true, numericality: { only_integer: true }
  validates :kind, presence: true
end
