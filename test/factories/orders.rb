FactoryBot.define do
  factory :order do
    user
    amount_cents { 10_000 }
    aasm_state { Order.aasm.initial_state.to_s }
  end
end
