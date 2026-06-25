user = User.create!(name: "Alice")
account = Account.create!(user: user, balance_cents: 100_000)

success_order = Order.create!(user: user, amount_cents: 10_000)
Orders::SucceedService.call(success_order)

canceled_order = Order.create!(user: user, amount_cents: 25_000)
Orders::SucceedService.call(canceled_order)
Orders::CancelService.call(canceled_order)
