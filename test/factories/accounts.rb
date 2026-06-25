FactoryBot.define do
  factory :account do
    user
    balance_cents { 100_000 }
  end
end
