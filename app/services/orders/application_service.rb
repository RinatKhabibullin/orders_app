module Orders
  class ApplicationService < ::ApplicationService
    class Error < StandardError; end
    class MissingAccount < Error; end
    class InsufficientFunds < Error; end

    def initialize(order)
      @order = order
    end

    private

    def lock_account!
      account = @order.account

      raise(MissingAccount, "order ##{@order.id} has no account") if account.nil?

      account.lock!
    end
  end
end
