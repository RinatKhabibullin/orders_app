class Order < ApplicationRecord
  include OrderStateMachine

  belongs_to :user
  has_one :account, through: :user
  has_many :account_transactions, dependent: :destroy

  has_one :charge, -> { charge }, class_name: AccountTransaction.name
  has_one :reversal, -> { reversal }, class_name: AccountTransaction.name

  validates :amount_cents, presence: true, numericality: { only_integer: true, greater_than: 0 }
end
