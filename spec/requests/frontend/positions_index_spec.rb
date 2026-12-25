require "rails_helper"

RSpec.describe "Frontend positions list", type: :request do
  let(:browser_headers) { { "Accept" => "text/html,application/xhtml+xml" } }
  let(:inertia_headers) do
    browser_headers.merge("X-Inertia" => "true", "X-Inertia-Version" => ViteRuby.digest)
  end

  it "renders the Inertia list for browser requests" do
    get "/positions", headers: browser_headers

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("positions/index")
  end

  it "starts at the first page by default" do
    get "/positions", headers: inertia_headers

    expect(response.parsed_body).to include("component" => "positions/index")
    expect(response.parsed_body.dig("props", "page")).to eq(1)
  end

  it "includes average ratings for list cards" do
    position = create(:position, ordinal_number: 0, average_vote: 3.5)

    get "/positions", headers: inertia_headers

    expect(response.parsed_body.dig("props", "positions")).to include(
      include("id" => position.id, "average_vote" => 3.5)
    )
  end

  it "passes the requested page to the list on an Inertia visit" do
    get "/positions", params: { page: 2 }, headers: inertia_headers

    expect(response.parsed_body.dig("props", "page")).to eq(2)
  end

  it "falls back to the first page for invalid page numbers" do
    get "/positions", params: { page: -1 }, headers: inertia_headers

    expect(response.parsed_body.dig("props", "page")).to eq(1)
  end
end
