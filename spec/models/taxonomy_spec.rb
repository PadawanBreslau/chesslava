require "rails_helper"

RSpec.describe "Chess taxonomy", type: :model do
  it "generates unique slugs from names" do
    level = Level.create!(name: "Level One", ordinal_value: 1)
    category = Category.create!(name: "Tactical Themes")
    duplicate = Category.create!(name: "Tactical Themes")

    expect(level.slug).to eq("level-one")
    expect(category.slug).to eq("tactical-themes")
    expect(duplicate.slug).to eq("tactical-themes-2")
  end

  it "requires a name, an integer level ordinal and a parent for subcategories" do
    expect(Category.new).not_to be_valid
    expect(Level.new(name: "Beginner", ordinal_value: 1.5)).not_to be_valid
    expect(Subcategory.new(name: "Forks")).not_to be_valid
  end

  it "generates subcategory slugs independently for each parent" do
    tactics = Category.create!(name: "Tactics")
    defense = Category.create!(name: "Defense")

    expect(tactics.subcategories.create!(name: "Double Attack").slug).to eq("double-attack")
    expect(tactics.subcategories.create!(name: "Double Attack").slug).to eq("double-attack-2")
    expect(defense.subcategories.create!(name: "Double Attack").slug).to eq("double-attack")
  end
end
