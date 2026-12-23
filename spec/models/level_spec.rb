require "rails_helper"

RSpec.describe Level do
  it "allows an open-ended range" do
    expect(build(:level, min_rating: 2200)).to be_valid
  end

  it "rejects negative, fractional, reversed, and upper-only bounds" do
    [ [ -1, 1000 ], [ 0, -1 ], [ 1.5, 1000 ], [ 0, 1000.5 ], [ 1000, 999 ], [ nil, 1000 ] ].each do |min, max|
      expect(build(:level, min_rating: min, max_rating: max)).not_to be_valid
    end
  end
end
