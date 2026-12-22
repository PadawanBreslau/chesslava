FactoryBot.define do
  factory :position_list do
    account
    sequence(:name) { |number| "List #{number}" }
  end
end
