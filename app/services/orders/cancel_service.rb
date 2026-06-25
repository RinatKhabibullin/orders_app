module Orders
  class CancelService < ApplicationService
    def call
      ApplicationRecord.transaction do
        account = lock_account!
        @order.reload

        charge = @order.charge

        @order.cancel!

        reverse_charge(account, charge) if charge
      end

      @order
    end

    private

    def reverse_charge(account, charge)
      @order.create_reversal!(
        account: account,
        amount_cents: -charge.amount_cents,
        reversed_charge: charge
      )

      account.update!(balance_cents: account.balance_cents - charge.amount_cents)
    end
  end
end
