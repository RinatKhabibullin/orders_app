FactoryBot.define do
  factory :account_transaction do
    account
    order
    amount_cents { -10_000 }
    kind { AccountTransaction.kind.charge }
  end
end
