FactoryBot.define do
  factory :level do
    sequence(:name) { |number| "Level #{number}" }
    sequence(:ordinal_value)
  end

  factory :category do
    sequence(:name) { |number| "Category #{number}" }
  end

  factory :subcategory do
    sequence(:name) { |number| "Subcategory #{number}" }
    category
  end

  factory :position do
    sequence(:ordinal_number)
    sequence(:fen) { |number| "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 #{number}" }
  end
end
