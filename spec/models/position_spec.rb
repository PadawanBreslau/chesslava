require "rails_helper"

RSpec.describe Position, type: :model do
  let(:fen) { build(:position).fen }
  subject(:position) { build(:position, fen: fen) }

  it "stores permitted metadata and generates a UUID" do
    position.player_white = "White"
    position.player_black = "Black"
    position.place = "Wrocław"
    position.year = 2026
    position.description = "Opening move"
    position.source = "Game record"
    position.save!

    expect(position.id).to match(/\A[0-9a-f]{8}-(?:[0-9a-f]{4}-){3}[0-9a-f]{12}\z/)
    expect(position.reload.year).to eq(2026)
  end

  it "allows additional metadata keys" do
    position.metadata = { "opening" => "Sicilian Defense" }

    expect(position).to be_valid
  end

  it "requires a unique ordinal number and FEN" do
    position.save!
    duplicate = build(:position, ordinal_number: position.ordinal_number, fen: position.fen)

    expect(duplicate).not_to be_valid
    expect(duplicate.errors.details[:ordinal_number]).to include(error: :taken, value: position.ordinal_number)
    expect(duplicate.errors.details[:fen]).to include(error: :taken, value: fen)

    expect(described_class.new).not_to be_valid
  end

  it "rejects malformed boards and FEN fields" do
    [
      fen.sub("PPPPPPPP/", ""), fen.sub("PPPPPPPP", "PPPPPPP"),
      fen.sub("/8/", "/44/"), fen.sub(" w ", " x "),
      fen.sub(" KQkq ", " KK "), fen.sub(" - ", " a9 "),
      fen.sub(/ 0 \d+\z/, " -1 1"), fen.sub(/\d+\z/, "0")
    ].each do |invalid_fen|
      position.fen = invalid_fen
      expect(position).not_to be_valid
      expect(position.errors[:fen]).not_to be_empty
    end
  end

  it "combines direct and inherited categories without duplicate membership" do
    level = create(:level, name: "Beginner", ordinal_value: 1)
    category = create(:category, name: "Tactics")
    subcategory = create(:subcategory, category: category, name: "Forks")
    position.save!
    position.levels << level
    position.subcategories << subcategory

    expect(level.positions).to contain_exactly(position)
    expect(subcategory.positions).to contain_exactly(position)
    expect(position.categories).to contain_exactly(category)
    expect(category.positions).to contain_exactly(position)

    position.direct_categories << category
    expect(position.categories).to contain_exactly(category)
    expect(category.positions).to contain_exactly(position)

    position.subcategories.delete(subcategory)
    expect(position.categories).to contain_exactly(category)
    position.direct_categories.delete(category)
    expect(category.positions).to be_empty
  end
end
