require "rails_helper"

RSpec.describe PositionsQuery do
  it "filters positions by level, category, and subcategory" do
    level = create(:level)
    category = create(:category)
    subcategory = create(:subcategory, category: category)
    matching = create(:position, levels: [ level ], subcategories: [ subcategory ])
    direct = create(:position, levels: [ level ], direct_categories: [ category ])
    unrelated = create(:position, levels: [ level ])

    expect(described_class.call(level: level)).to contain_exactly(matching, direct, unrelated)
    expect(described_class.call(category: category)).to contain_exactly(matching, direct)
    expect(described_class.call(subcategory: subcategory)).to contain_exactly(matching)
    expect(described_class.call(level: level, category: category)).to contain_exactly(matching, direct)
  end
end
