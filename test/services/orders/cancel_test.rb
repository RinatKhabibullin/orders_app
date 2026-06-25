require "test_helper"

module Orders
  class CancelTest < ActiveSupport::TestCase
    INITIAL_BALANCE_CENTS = 100_000
    ORDER_AMOUNT_CENTS = 10_000

    setup do
      @user = create(:user)
      @account = create(:account, user: @user, balance_cents: INITIAL_BALANCE_CENTS)
      @order = create(:order, user: @user, amount_cents: ORDER_AMOUNT_CENTS)
    end

    test "canceling a created order leaves the balance untouched" do
      assert_no_difference -> { @order.account_transactions.count } do
        CancelService.call(@order)
      end

      assert @order.reload.canceled?
      assert_equal INITIAL_BALANCE_CENTS, @account.reload.balance_cents
    end

    test "reverses a successful order" do
      SucceedService.call(@order)
      charge = @order.charge
      assert_equal 90_000, @account.reload.balance_cents

      assert_difference -> { @order.account_transactions.count }, 1 do
        CancelService.call(@order)
      end

      assert @order.reload.canceled?

      reversal = @order.reversal

      assert reversal.reversal?
      assert_equal 10_000, reversal.amount_cents
      assert_equal charge, reversal.reversed_charge

      assert_equal INITIAL_BALANCE_CENTS, @account.reload.balance_cents
      assert_equal 0, @account.account_transactions.sum(:amount_cents)
    end

    test "cannot cancel an already canceled order" do
      CancelService.call(@order)

      assert_raises(AASM::InvalidTransition) { CancelService.call(@order) }
    end

    test "requires an account" do
      orphan = create(:order)

      assert_raises(ApplicationService::MissingAccount) { CancelService.call(orphan) }
      assert orphan.reload.created?
    end
  end
end
