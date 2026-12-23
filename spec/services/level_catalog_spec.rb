require "rails_helper"

RSpec.describe LevelCatalog do
  it "defines five ordered rating bands without gaps or overlaps" do
    described_class.call

    expect(Level.order(:ordinal_value).pluck(:slug, :min_rating, :max_rating)).to eq([
      [ "beginner", 0, 1000 ],
      [ "novice", 1001, 1300 ],
      [ "intermediate", 1301, 1600 ],
      [ "advanced", 1601, 2199 ],
      [ "master", 2200, nil ]
    ])
  end

  it "updates existing levels in place and leaves other levels and position assignments alone" do
    beginner = create(:level, name: "Beginner", ordinal_value: 10, description: "Custom notes")
    expert = create(:level, name: "Expert", ordinal_value: 11)
    custom_level = create(:level, name: "Custom", ordinal_value: 11)
    position = create(:position, levels: [ beginner, expert, custom_level ])

    described_class.call

    expect(beginner.reload).to have_attributes(ordinal_value: 1, min_rating: 0, max_rating: 1000, description: "Custom notes")
    expect(custom_level.reload).to have_attributes(ordinal_value: 11, min_rating: nil, max_rating: nil)
    expect { expert.reload }.to raise_error(ActiveRecord::RecordNotFound)
    expect(position.reload.levels).to contain_exactly(beginner, custom_level)
    expect { described_class.call }.not_to change { Level.order(:id).map(&:attributes) }
  end

  it "provides a distinct level name in each supported Studio language" do
    described_class.call
    levels = Level.order(:ordinal_value).to_a

    StudioLocale::LANGUAGES.each do |language|
      labels = levels.map { |level| StudioLocale::TAXONOMY.fetch("levels").fetch(level.slug).fetch(language) }
      expect(labels).to all(be_present)
      expect(labels.uniq.size).to eq(5)
    end
  end
end
