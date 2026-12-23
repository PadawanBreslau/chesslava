require "rails_helper"

RSpec.describe "Frontend position analysis", type: :request do
  let(:position) { create(:position, solution: "e4") }
  let(:engine) { Rails.root.join("engine", "stockfish") }
  let(:path) { "/positions/#{position.id}/analysis" }

  before { allow(PositionAnalysis).to receive(:engines).and_return("stockfish" => engine) }

  it "passes the selected engine, stored FEN, and played moves to analysis" do
    expect(PositionAnalysis).to receive(:call).with(engine, position.fen, "e2e4").and_return([ "e7e5 g1f3" ])

    post path, params: { engine: "stockfish", moves: "e2e4" }, as: :json

    expect(response).to have_http_status(:ok)
    expect(response.parsed_body).to eq("lines" => [ "e7e5 g1f3" ])
  end

  it "rejects a name that is not in the server's engine list" do
    expect(PositionAnalysis).not_to receive(:call)

    post path, params: { engine: "missing", moves: "" }, as: :json

    expect(response).to have_http_status(:unprocessable_content)
  end

  it "rejects illegal moves" do
    post path, params: { engine: "stockfish", moves: "e2e5" }, as: :json

    expect(response).to have_http_status(:unprocessable_content)
  end
end
