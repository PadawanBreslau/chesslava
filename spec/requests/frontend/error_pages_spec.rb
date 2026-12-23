require "rails_helper"

RSpec.describe "Studio error pages", type: :request do
  let(:browser_headers) { { "Accept" => "text/html,application/xhtml+xml" } }
  let(:inertia_headers) { browser_headers.merge("X-Inertia" => "true") }

  before do
    allow(Rails.application).to receive(:env_config).and_wrap_original do |original|
      original.call.merge("action_dispatch.show_detailed_exceptions" => false, "action_dispatch.show_exceptions" => :all)
    end
  end

  [ "/positions/something-wrong", "/positionswrongurl" ].each do |path|
    it "serves the studio error page with HTTP 404 for #{path}" do
      get path, headers: browser_headers

      expect(response).to have_http_status(:not_found)
      expect(response.body).to include("errors/show")
      expect(response.headers["Cache-Control"]).to include("no-store")
    end
  end

  it "offers an archive puzzle on an Inertia 404 without changing the URL" do
    position = create(:position, solution: "e4")
    path = "/positions/something-wrong"
    get path, headers: inertia_headers

    expect(response).to have_http_status(:not_found)
    expect(response.headers["X-Inertia"]).to eq("true")
    expect(response.parsed_body).to include("component" => "errors/show", "url" => path)
    expect(response.parsed_body.dig("props", "positions")).to contain_exactly(
      a_hash_including("id" => position.id, "fen" => position.fen, "solution" => "e4")
    )
  end

  it "serves the studio error page with HTTP 500 without querying for puzzles" do
    allow(PositionFinder).to receive(:call).and_raise(ActiveRecord::ConnectionNotEstablished, "internal detail")
    expect(Position).not_to receive(:where)

    get "/positions/7", headers: inertia_headers

    expect(response).to have_http_status(:internal_server_error)
    expect(response.parsed_body).to include("component" => "errors/show", "url" => "/positions/7")
    expect(response.parsed_body["props"]).to include("status" => 500, "retryable" => true)
    expect(response.body).not_to include("internal detail")
  end

  it "preserves the static error page if rendering the studio page fails" do
    allow(Frontend::ErrorsController).to receive(:action).with(:not_found).and_raise(StandardError)

    get "/positionswrongurl", headers: browser_headers

    expect(response).to have_http_status(:not_found)
    expect(response.body).to eq(Rails.public_path.join("404.html").read)
  end

  it "preserves JSON routing errors for API clients" do
    get "/api/v1/unknown", headers: { "Accept" => "application/json" }

    expect(response).to have_http_status(:not_found)
    expect(response.parsed_body).to include("status" => 404, "error" => "Not Found")
  end
end
