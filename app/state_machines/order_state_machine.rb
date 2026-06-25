module OrderStateMachine
  extend ActiveSupport::Concern

  included do
    include AASM

    aasm do
      state :created, initial: true
      state :success
      state :canceled

      event :succeed do
        transitions from: :created, to: :success
      end

      event :cancel do
        transitions from: [ :created, :success ], to: :canceled
      end
    end
  end
end
