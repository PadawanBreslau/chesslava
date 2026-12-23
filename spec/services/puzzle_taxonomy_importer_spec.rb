require "rails_helper"

RSpec.describe PuzzleTaxonomyImporter do
  it "imports the six categories and assigns themes to their parents in catalog order" do
    described_class.call

    expect(Category.order(:ordinal_number).pluck(:slug)).to eq(
      %w[tactics endgames opening strategy attacking-the-king calculation-and-defense]
    )
    expect(Category.find_by!(slug: "attacking-the-king").subcategories.pluck(:slug))
      .to start_with("attacking-f2-or-f7", "kingside-attack")
    expect(Category.find_by!(slug: "endgames").subcategories.find_by!(slug: "zugzwang").name).to eq("Zugzwang")
  end

  it "fills missing records without changing existing records or position assignments" do
    tactics = create(:category, name: "Tactics", description: "Custom notes", ordinal_number: 50)
    forks = create(:subcategory, category: tactics, name: "Forks", ordinal_number: 50)
    position = create(:position, subcategories: [ forks ])
    other_forks = create(:subcategory, name: "Forks")

    expect { described_class.call }.not_to change { [ tactics.reload.attributes, forks.reload.attributes ] }
    expect(tactics.subcategories).to include(forks, have_attributes(slug: "pins"))
    expect(tactics.subcategories).not_to include(other_forks)
    expect(position.reload.subcategories).to contain_exactly(forks)
    expect { described_class.call }.not_to change { [ Category.count, Subcategory.count ] }
  end

  it "has a Studio label for every imported category and subcategory in every supported language" do
    described_class.call

    Category.find_each { |category| expect_localized("categories", category.slug) }
    Subcategory.includes(:category).find_each do |subcategory|
      expect_localized("subcategories", "#{subcategory.category.slug}/#{subcategory.slug}")
    end
    I18n.with_locale(:pl) do
      expect(StudioLocale.taxonomy_name("subcategories", "attacking-the-king/mate-in-2", "Mate in 2")).to eq("Mat w 2 ruchach")
    end
  end

  def expect_localized(kind, slug)
    labels = StudioLocale::TAXONOMY.fetch(kind).fetch(slug)
    expect(labels.keys).to contain_exactly(*StudioLocale::LANGUAGES)
    expect(labels.values).to all(be_present)
  end
end
