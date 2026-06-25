FactoryBot.define do
  factory :user do
    sequence(:name) { |n| "User #{n}" }

    trait :with_account do
      after(:create) do |user|
        create(:account, user: user)
      end
    end
  end
end
