require "rails_helper"

RSpec.describe "Position voting", type: :request do
  include Devise::Test::IntegrationHelpers
  include ActiveJob::TestHelper

  let!(:position) { create(:position, ordinal_number: 1) }
  let(:account) { create(:account) }
  let(:path) { "/api/v1/positions/#{position.id}/votes" }

  it "requires an account rather than an administrator or anonymous visitor" do
    post path, params: { stars: 5 }, as: :json
    expect(response).to have_http_status(:unauthorized)

    sign_in create(:administrator)
    post path, params: { stars: 5 }, as: :json
    expect(response).to have_http_status(:unauthorized)
    expect(position.position_votes.count).to eq(0)
  end

  it "creates one vote per account and allows the account to change it" do
    sign_in account

    expect { post path, params: { stars: 3 }, as: :json }
      .to have_enqueued_job(RecalculatePositionAverageVoteJob).with(position.id)
    expect(response).to have_http_status(:created)
    expect(response.parsed_body).to include("account_id" => account.id, "stars" => 3)

    expect { post path, params: { stars: 5 }, as: :json }
      .to have_enqueued_job(RecalculatePositionAverageVoteJob).with(position.id)
    expect(response).to have_http_status(:ok)
    expect(position.position_votes.count).to eq(1)
    expect(position.position_votes.first.stars).to eq(5)

    sign_out account
    sign_in create(:account)
    post path, params: { stars: 1 }, as: :json
    expect(position.position_votes.count).to eq(2)
  end

  it "rejects missing, fractional, and out-of-range stars without changing a vote" do
    sign_in account
    post path, params: { stars: 4 }, as: :json

    [ nil, 0, 6, 2.5, "abc" ].each do |stars|
      post path, params: { stars: stars }, as: :json
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body["errors"]).to be_present
    end
    expect(position.position_votes.first.stars).to eq(4)
  end

  it "returns 404 for an unknown position" do
    sign_in account
    post "/api/v1/positions/#{SecureRandom.uuid}/votes", params: { stars: 4 }, as: :json

    expect(response).to have_http_status(:not_found)
  end

  it "returns all votes on a detail response and only the average on list responses" do
    second = create(:account)
    create(:position_vote, position: position, account: account, stars: 3)
    create(:position_vote, position: position, account: second, stars: 4)
    RecalculatePositionAverageVoteJob.perform_now(position.id)

    get "/api/v1/positions/#{position.id}"
    expect(response.parsed_body).to include("average_vote" => 3.5)
    expect(response.parsed_body["votes"]).to contain_exactly(
      include("account_id" => account.id, "stars" => 3),
      include("account_id" => second.id, "stars" => 4)
    )

    get "/api/v1/positions"
    expect(response.parsed_body["positions"].first).to include("average_vote" => 3.5)
    expect(response.parsed_body["positions"].first).not_to have_key("votes")
  end

  it "filters every public position list above a threshold, retaining unrated positions" do
    level = create(:level)
    position.levels << level
    equal = create(:position, levels: [ level ])
    above = create(:position, levels: [ level ])
    create(:position_vote, position: equal, account: account, stars: 3)
    create(:position_vote, position: above, account: account, stars: 5)
    [ equal, above ].each { |item| RecalculatePositionAverageVoteJob.perform_now(item.id) }

    [ "/api/v1/positions", "/api/v1/levels/#{level.id}/positions" ].each do |url|
      get url, params: { min_average_vote: 3 }
      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["positions"].pluck("id")).to contain_exactly(position.id, above.id)
      expect(response.parsed_body["pagination"]["count"]).to eq(2)
    end
  end

  it "rejects invalid thresholds" do
    [ "bad", "-1", "5.1", "NaN" ].each do |threshold|
      get "/api/v1/positions", params: { min_average_vote: threshold }
      expect(response).to have_http_status(:bad_request)
    end
  end
end
