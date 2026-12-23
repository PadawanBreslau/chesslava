require "rails_helper"

RSpec.describe "Frontend position page", type: :request do
  let!(:position) { create(:position, ordinal_number: 7, solution: "e4", player_white: "Anna") }
  let(:browser_headers) { { "Accept" => "text/html,application/xhtml+xml" } }

  it "renders the Inertia position page for browser requests" do
    get "/positions/7", headers: browser_headers

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("positions/show")
  end

  it "returns Inertia JSON for Inertia visits" do
    get "/positions/#{position.id}", headers: browser_headers.merge("X-Inertia" => "true")

    expect(response.parsed_body).to include("component" => "positions/show")
    expect(response.parsed_body.dig("props", "position")).to include("ordinal_number" => 7, "solution" => "e4")
  end

  it "does not serve the JSON API under the frontend path" do
    get "/api/v1/positions/7", headers: { "Accept" => "application/json" }

    expect(response.parsed_body).to include("id" => position.id)
  end

  it "returns 404 for unknown positions" do
    get "/positions/999", headers: browser_headers

    expect(response).to have_http_status(:not_found)
  end

  it "renders the 404 page for malformed position identifiers" do
    get "/positions/x", headers: browser_headers

    expect(response).to have_http_status(:not_found)
    expect(response.body).to include("This page stepped off the board.")
  end

  it "renders the 404 page for unknown browser routes" do
    get "/positionsx", headers: browser_headers

    expect(response).to have_http_status(:not_found)
    expect(response.body).to include("This page stepped off the board.")
  end

  it "exposes the branded error pages through routes" do
    get "/404"
    expect(response).to have_http_status(:not_found)
    expect(response.body).to include("ERROR 404")

    get "/500"
    expect(response).to have_http_status(:internal_server_error)
    expect(response.body).to include("ERROR 500")
  end
end
