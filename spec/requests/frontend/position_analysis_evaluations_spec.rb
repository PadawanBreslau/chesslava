require "rails_helper"

RSpec.describe "Frontend position analysis evaluations", type: :request do
  let(:position) { create(:position, solution: "e4") }
  let(:engine) { Rails.root.join("engine", "stockfish") }
  let(:path) { "/positions/#{position.id}/analysis" }

  before { allow(PositionAnalysis).to receive(:engines).and_return("stockfish" => engine) }

  it "returns aligned evaluation metadata without changing the three-argument analysis call" do
    expect(PositionAnalysis).to receive(:call).with(engine, position.fen, "e2e4")
      .and_yield([ { score: -0.42, depth: 16 }, { mate: 3, score_bound: :lowerbound, depth: 15 } ])
      .and_return([ "e7e5 g1f3", "c7c5 g1f3" ])

    post path, params: { engine: "stockfish", moves: "e2e4" }, as: :json

    expect(response).to have_http_status(:ok)
    expect(response.parsed_body).to eq(
      "lines" => [ "e7e5 g1f3", "c7c5 g1f3" ],
      "evaluations" => [
        { "score" => -0.42, "depth" => 16 },
        { "mate" => 3, "score_bound" => "lowerbound", "depth" => 15 }
      ]
    )
  end

  it "keeps the legacy response when analysis does not yield metadata" do
    expect(PositionAnalysis).to receive(:call).with(engine, position.fen, "")
      .and_return([ "e2e4" ])

    post path, params: { engine: "stockfish", moves: "" }, as: :json

    expect(response.parsed_body).to eq("lines" => [ "e2e4" ])
  end

  it "does not fabricate scores for a bestmove-only fallback" do
    expect(PositionAnalysis).to receive(:call).with(engine, position.fen, "")
      .and_yield([ {} ]).and_return([ "e2e4" ])

    post path, params: { engine: "stockfish", moves: "" }, as: :json

    expect(response.parsed_body).to eq("lines" => [ "e2e4" ], "evaluations" => [ {} ])
  end

  it "returns empty arrays for a terminal engine response" do
    expect(PositionAnalysis).to receive(:call).with(engine, position.fen, "")
      .and_yield([]).and_return([])

    post path, params: { engine: "stockfish", moves: "" }, as: :json

    expect(response.parsed_body).to eq("lines" => [], "evaluations" => [])
  end
end
