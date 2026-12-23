require "rails_helper"

RSpec.describe LichessPositionImporter do
  let(:row) do
    {
      "PuzzleId" => "stVYb",
      "FEN" => "r2q1rk1/ppp2pbp/3pbnp1/2nN2N1/2B1P3/5Q2/PPP2PPP/R1B1K2R b KQ - 1 10",
      "Moves" => "e6g4 d5f6 d8f6 f3g4",
      "Rating" => 1600,
      "Popularity" => 0,
      "Themes" => %w[fork opening unknownTheme]
    }
  end

  before do
    LevelCatalog.call
    PuzzleTaxonomyImporter.call
  end

  def import(*rows)
    described_class.new.call(rows.map { |row| { "row" => row } })
  end

  it "uses the board after the setup move, stores the solution, and assigns themes and a rating level" do
    create(:position, ordinal_number: 50)

    expect { import(row) }.to change(Position, :count).by(1)

    position = Position.find_by!(external_id: "stVYb")
    expect(position.ordinal_number).to eq(51)
    expect(position.fen).to eq("r2q1rk1/ppp2pbp/3p1np1/2nN2N1/2B1P1b1/5Q2/PPP2PPP/R1B1K2R w KQ - 2 11")
    expect(position.solution).to eq("Nxf6+ Qxf6 Qxg4")
    expect(position.source).to eq("https://lichess.org/training/stVYb")
    expect(position.levels.pluck(:slug)).to eq([ "intermediate" ])
    expect(position.subcategories.pluck(:slug)).to contain_exactly("forks", "opening-tactics")
  end

  it "supports promotions and the open-ended rating level" do
    import(row.merge("FEN" => "4k3/P7/8/8/8/8/8/4K3 b - - 0 1", "Moves" => "e8d7 a7a8q", "Rating" => 3200))

    position = Position.find_by!(external_id: "stVYb")
    expect(position.solution).to eq("a8=Q")
    expect(position.levels.pluck(:slug)).to eq([ "master" ])
  end

  it "skips negative popularity, repeated puzzle IDs, and duplicate FENs without updating existing positions" do
    seen = create(:position, external_id: "seen", solution: "original")

    expect do
      import(row.merge("PuzzleId" => "negative", "Popularity" => -1), row.merge("PuzzleId" => "seen"), row,
             row.merge("PuzzleId" => "sameFen"), row)
    end.to change(Position, :count).by(1)

    expect(seen.reload.solution).to eq("original")
    expect(Position.where(external_id: %w[negative sameFen])).to be_empty
  end

  it "rejects a malformed source FEN before passing it to the chess engine" do
    expect(Chess::Game).not_to receive(:load_fen)
    expect { import(row.merge("FEN" => "8R/8/8/8/8/8/8/8 w - - 0 1")) }.to raise_error(ArgumentError, /FEN/)
  end
end
