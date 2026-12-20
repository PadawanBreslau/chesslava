require "rails_helper"

RSpec.describe "Taxonomy ordinal numbers", type: :model do
  it "requires an integer ordinal number for categories and subcategories" do
    category = build(:category, ordinal_number: nil)
    subcategory = build(:subcategory, ordinal_number: 1.5)

    expect(category).not_to be_valid
    expect(subcategory).not_to be_valid
    expect(build(:category, ordinal_number: 1)).to be_valid
  end

  it "sorts a category's subcategories by ordinal number" do
    category = create(:category)
    last = create(:subcategory, category: category, name: "A", ordinal_number: 2)
    first = create(:subcategory, category: category, name: "B", ordinal_number: 1)

    expect(category.subcategories).to eq([ first, last ])
  end
end
