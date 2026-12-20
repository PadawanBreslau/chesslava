FactoryBot.define do
  factory :account do
    sequence(:email) { |number| "account#{number}@example.test" }
    password { "example passphrase" }
  end

  factory :administrator do
    sequence(:email) { |number| "administrator#{number}@example.test" }
    password { "example passphrase" }
  end
end
