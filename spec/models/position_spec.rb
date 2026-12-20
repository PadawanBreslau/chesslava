require "rails_helper"

RSpec.describe Position, type: :model do
  let(:fen) { "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1" }
  subject(:position) { described_class.new(ordinal_number: 1, fen: fen) }

  it "stores permitted metadata and generates a UUID" do
    position.metadata = { player_white: "White", player_black: "Black", place: "Wrocław",
                          year: 2026, description: "Opening move", source: "Game record" }
    position.save!

    expect(position.id).to match(/\A[0-9a-f]{8}-(?:[0-9a-f]{4}-){3}[0-9a-f]{12}\z/)
    expect(position.reload.metadata).to include("year" => 2026)
  end

  it "rejects unknown metadata keys and non-object JSON" do
    [ { extra: "value" }, [ "description" ], "description" ].each do |metadata|
      position.metadata = metadata
      expect(position).not_to be_valid
      expect(position.errors[:metadata]).not_to be_empty
    end
  end

  it "requires a unique ordinal number and FEN" do
    position.save!
    duplicate = position.dup

    expect(duplicate).not_to be_valid
    expect(duplicate.errors.details[:ordinal_number]).to include(error: :taken, value: 1)
    expect(duplicate.errors.details[:fen]).to include(error: :taken, value: fen)

    expect(described_class.new).not_to be_valid
  end

  it "rejects malformed boards and FEN fields" do
    [
      fen.sub("PPPPPPPP/", ""), fen.sub("PPPPPPPP", "PPPPPPP"),
      fen.sub("/8/", "/44/"), fen.sub(" w ", " x "),
      fen.sub(" KQkq ", " KK "), fen.sub(" - ", " a9 "),
      fen.sub(" 0 1", " -1 1"), fen.sub(/1\z/, "0")
    ].each do |invalid_fen|
      position.fen = invalid_fen
      expect(position).not_to be_valid
      expect(position.errors[:fen]).not_to be_empty
    end
  end

  it "combines direct and inherited categories without duplicate membership" do
    level = Level.create!(name: "Beginner", ordinal_value: 1)
    category = Category.create!(name: "Tactics")
    subcategory = category.subcategories.create!(name: "Forks")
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
