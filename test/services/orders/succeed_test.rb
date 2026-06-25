require "test_helper"

module Orders
  class SucceedTest < ActiveSupport::TestCase
    INITIAL_BALANCE_CENTS = 100_000
    ORDER_AMOUNT_CENTS = 10_000

    setup do
      @user = create(:user)
      @account = create(:account, user: @user, balance_cents: INITIAL_BALANCE_CENTS)
      @order = create(:order, user: @user, amount_cents: ORDER_AMOUNT_CENTS)
    end

    test "succeeds and charges the account" do
      assert_difference -> { @order.account_transactions.count }, 1 do
        SucceedService.call(@order)
      end

      assert @order.reload.success?
      assert_equal 90_000, @account.reload.balance_cents

      charge = @order.charge

      assert charge.charge?
      assert_equal(-10_000, charge.amount_cents)
    end

    test "does not charge twice" do
      SucceedService.call(@order)

      assert_raises(AASM::InvalidTransition) { SucceedService.call(@order) }

      assert_equal 90_000, @account.reload.balance_cents
      assert_equal 1, @order.reload.account_transactions.count
    end

    test "rejects when balance is insufficient" do
      @account.update!(balance_cents: 5_000)

      assert_raises(ApplicationService::InsufficientFunds) { SucceedService.call(@order) }

      assert @order.reload.created?
      assert_nil @order.charge
      assert_equal 5_000, @account.reload.balance_cents
    end

    test "requires an account" do
      orphan = create(:order)

      assert_raises(ApplicationService::MissingAccount) { SucceedService.call(orphan) }
      assert orphan.reload.created?
    end

    test "rolls back on ledger write failure" do
      create(
        :account_transaction,
        account: @account,
        order: @order,
        amount_cents: -ORDER_AMOUNT_CENTS,
        kind: AccountTransaction.kind.charge
      )

      assert_raises(ActiveRecord::RecordNotUnique) { SucceedService.call(@order) }

      assert @order.reload.created?
      assert_equal INITIAL_BALANCE_CENTS, @account.reload.balance_cents
    end
  end
end
