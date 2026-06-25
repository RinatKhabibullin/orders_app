module Orders
  class SucceedService < ApplicationService
    def call
      ApplicationRecord.transaction do
        account = lock_account!
        @order.reload

        ensure_sufficient_funds!(account)
        @order.succeed!

        @order.create_charge!(
          account: account,
          amount_cents: -@order.amount_cents
        )

        account.update!(balance_cents: account.balance_cents - @order.amount_cents)
      end

      @order
    end

    private

    def ensure_sufficient_funds!(account)
      return if account.balance_cents >= @order.amount_cents

      raise(
        InsufficientFunds,
        "account ##{account.id} balance #{account.balance_cents} is less than order amount #{@order.amount_cents}"
      )
    end
  end
end
