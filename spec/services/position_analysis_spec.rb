require "rails_helper"

RSpec.describe PositionAnalysis do
  it "finds legal continuations from a played move with the bundled UCI engine" do
    skip "Bundled Stockfish requires x86-64 Linux" unless RUBY_PLATFORM.include?("x86_64-linux")

    engine = described_class.engines.fetch("stockfish")
    fen = "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
    lines = described_class.call(engine, fen, "e2e4")

    expect(lines.size).to be_between(1, 3)
    lines.each do |line|
      game = Chess::Game.load_fen(fen)
      game.move("e2e4")
      expect { game.moves = line.split }.not_to raise_error
    end
  end
end
