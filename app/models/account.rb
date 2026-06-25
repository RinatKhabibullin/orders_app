class Account < ApplicationRecord
  belongs_to :user
  has_many :account_transactions, dependent: :destroy

  validates :balance_cents, presence: true, numericality: { only_integer: true }
end
