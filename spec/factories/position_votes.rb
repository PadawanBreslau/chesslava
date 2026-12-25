FactoryBot.define do
  factory :position_vote do
    position
    account
    stars { 4 }
  end
end
