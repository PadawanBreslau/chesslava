require "rails_helper"

RSpec.describe "Unmatched studio routes", type: :request do
  let(:browser_headers) { { "Accept" => "text/html,application/xhtml+xml" } }

  [ "/positionswrongurl", "/unrecognized/nested/path.txt?from=library", "/positions/something-wrong" ].each do |path|
    it "serves the studio 404 at #{path} with default exception settings" do
      get path, headers: browser_headers

      expect(response).to have_http_status(:not_found)
      expect(response.body).to include("errors/show")
      expect(response).not_to be_redirect
    end
  end

  it "returns an empty 404 for unmatched HEAD requests" do
    head "/unrecognized/path", headers: browser_headers

    expect(response).to have_http_status(:not_found)
    expect(response.body).to be_empty
  end

  it "preserves the original URL on unmatched Inertia visits" do
    path = "/unknown/path?from=library"
    headers = browser_headers.merge("X-Inertia" => "true", "X-Inertia-Version" => ViteRuby.digest)
    get path, headers: headers

    expect(response).to have_http_status(:not_found)
    expect(response.parsed_body).to include("component" => "errors/show", "url" => path)
  end

  it "returns a JSON 404 for unmatched API requests with a JSON extension" do
    get "/api/v1/unrecognized.json"

    expect(response).to have_http_status(:not_found)
    expect(response.parsed_body).to include("status" => 404, "error" => "Not Found")
  end

  it "leaves existing routes reachable" do
    get "/positions", headers: browser_headers

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("positions/index")
  end
end
