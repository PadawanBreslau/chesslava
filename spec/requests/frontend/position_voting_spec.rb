require "rails_helper"

RSpec.describe "Frontend position voting", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:position) { create(:position) }
  let(:account) { create(:account) }
  let(:headers) { { "Accept" => "text/html", "X-Inertia" => "true", "X-Inertia-Version" => ViteRuby.digest } }

  it "does not identify another account's vote to a guest" do
    create(:position_vote, position: position, account: account, stars: 4)

    get "/positions/#{position.id}", headers: headers

    expect(response.parsed_body.fetch("props")).to include("signedIn" => false, "userVote" => nil)
    expect(response.parsed_body.dig("props", "position", "votes")).to contain_exactly(include("stars" => 4))
  end

  it "identifies only the current account's vote and reflects changes" do
    own_vote = create(:position_vote, position: position, account: account, stars: 2)
    create(:position_vote, position: position, stars: 5)
    sign_in account

    get "/positions/#{position.id}", headers: headers
    expect(response.parsed_body.fetch("props").fetch("userVote")).to eq("id" => own_vote.id, "stars" => 2)

    post "/api/v1/positions/#{position.id}/votes", params: { stars: 4 }, as: :json
    expect(response).to have_http_status(:ok)
    get "/positions/#{position.id}", headers: headers

    expect(response.parsed_body.fetch("props").fetch("userVote")).to eq("id" => own_vote.id, "stars" => 4)
    expect(position.position_votes.count).to eq(2)
  end

  it "does not assign another account's vote to the current account" do
    create(:position_vote, position: position, stars: 3)
    sign_in account

    get "/positions/#{position.id}", headers: headers

    expect(response.parsed_body.fetch("props")).to include("signedIn" => true, "userVote" => nil)
  end
end
