require "rails_helper"

RSpec.describe PositionAnalysis, "evaluation metadata" do
  let(:engine_class) { described_class.const_get(:Engine) }
  let(:engine) { engine_class.allocate }
  let(:engine_path) { Rails.root.join("engine", "stockfish") }
  let(:fen) { "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1" }
  let(:output) { [ "bestmove e2e4" ] }
  let(:remaining_output) { [] }

  before do
    allow(engine_class).to receive(:new).and_return(engine)
    allow(engine).to receive(:send_command).with("uci").and_return([])
    allow(engine).to receive(:send_command).with("isready").and_return([])
    allow(engine).to receive(:send_command).with("position", "fen", anything).and_return([])
    allow(engine).to receive(:send_command).with("go", "movetime", 500).and_return(output)
    allow(engine).to receive(:engine_response).with(until_token: "bestmove").and_return(remaining_output)
    allow(engine).to receive(:close)
  end

  it "returns strings without requiring a metadata block" do
    expect(described_class.call(engine_path, fen, "")).to eq([ "e2e4" ])
    expect(engine).to have_received(:close)
  end

  context "with final MultiPV output arriving after the initial response" do
    let(:output) do
      [
        "info depth 8 multipv 1 score cp 17 pv e2e4 e7e5",
        "info depth 8 multipv 2 score cp 8 pv d2d4 d7d5"
      ]
    end
    let(:remaining_output) do
      [
        "info depth 12 time 500 multipv 3 score cp -32 pv c2c4 e7e5",
        "info depth 12 multipv 2 score cp 24 pv d2d4 g8f6",
        "info depth 12 multipv 4 score cp -61 pv g1f3 d7d5",
        "info depth 13 multipv 1 score cp 43 pv e2e4 c7c5",
        "bestmove e2e4"
      ]
    end

    it "yields final pawn scores and depths aligned with the first three ranked lines" do
      evaluations = nil
      lines = described_class.call(engine_path, fen, "") { |data| evaluations = data }

      expect(lines).to eq([ "e2e4 c7c5", "d2d4 g8f6", "c2c4 e7e5" ])
      expect(evaluations).to eq([
        { score: 0.43, depth: 13 },
        { score: 0.24, depth: 12 },
        { score: -0.32, depth: 12 }
      ])
      expect(engine).to have_received(:engine_response).with(until_token: "bestmove")
      expect(engine).to have_received(:close)
    end

    it "keeps the legacy string array when no metadata block is supplied" do
      expect(described_class.call(engine_path, fen, "")).to eq([ "e2e4 c7c5", "d2d4 g8f6", "c2c4 e7e5" ])
    end
  end

  context "with Black to move after a played move" do
    let(:output) { [ "info depth 14 score cp -125 pv e7e5 g1f3", "bestmove e7e5" ] }

    it "preserves the engine's side-to-move score without normalizing it to White" do
      expect { |metadata| described_class.call(engine_path, fen, "e2e4", &metadata) }
        .to yield_with_args([ { score: -1.25, depth: 14 } ])
      expect(engine).to have_received(:send_command).with("position", "fen", "#{fen} moves e2e4")
    end
  end

  context "with mate scores and bounds" do
    let(:output) do
      [
        "info depth 20 multipv 1 score mate 3 lowerbound pv e2e4",
        "info depth 20 multipv 2 score mate -4 upperbound pv d2d4",
        "info depth 20 multipv 3 score cp 0 lowerbound pv g1f3",
        "bestmove e2e4"
      ]
    end

    it "keeps mate distances, zero scores, and symbolic bounds separate" do
      expect { |metadata| described_class.call(engine_path, fen, "", &metadata) }
        .to yield_with_args([
          { mate: 3, score_bound: :lowerbound, depth: 20 },
          { mate: -4, score_bound: :upperbound, depth: 20 },
          { score: 0.0, score_bound: :lowerbound, depth: 20 }
        ])
    end
  end

  context "when the final variation has no score" do
    let(:output) do
      [
        "info depth 10 multipv 1 score cp 30 pv e2e4",
        "info depth 11 multipv 1 pv d2d4",
        "info multipv 2 pv g1f3",
        "bestmove d2d4"
      ]
    end

    it "does not reuse stale scores or invent evaluations" do
      evaluations = nil
      lines = described_class.call(engine_path, fen, "") { |data| evaluations = data }

      expect(lines).to eq([ "d2d4", "g1f3" ])
      expect(evaluations).to eq([ { depth: 11 }, {} ])
    end
  end

  it "yields an empty metadata object for a bestmove-only fallback" do
    expect { |metadata| described_class.call(engine_path, fen, "", &metadata) }.to yield_with_args([ {} ])
  end

  context "without a playable best move" do
    let(:output) { [ "info depth 0 score mate 0", "bestmove (none)" ] }

    it "returns and yields empty arrays rather than inventing a line" do
      evaluations = nil
      lines = described_class.call(engine_path, fen, "") { |data| evaluations = data }

      expect(lines).to eq([])
      expect(evaluations).to eq([])
    end
  end

  context "when the engine times out" do
    before { allow(engine).to receive(:send_command).with("go", "movetime", 500).and_raise(Timeout::Error) }

    it "closes the engine and releases the search slot" do
      expect { described_class.call(engine_path, fen, "") }.to raise_error(described_class::Unavailable)
      expect(engine).to have_received(:close)
      expect(described_class::SEARCH_SLOT).not_to be_locked
    end
  end

  it "still closes the engine and releases the search slot if the metadata callback fails" do
    expect { described_class.call(engine_path, fen, "") { raise "metadata failure" } }
      .to raise_error(RuntimeError, "metadata failure")
    expect(engine).to have_received(:close)
    expect(described_class::SEARCH_SLOT).not_to be_locked
  end
end
