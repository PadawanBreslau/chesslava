require "rails_helper"

RSpec.describe "Public level ratings", type: :request do
  it "returns the rating bounds, including an open-ended maximum" do
    LevelCatalog.call

    get api_v1_levels_path

    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.first).to include("name" => "Beginner", "min_rating" => 0, "max_rating" => 1000)
    expect(response.parsed_body.last).to include("name" => "Master", "min_rating" => 2200, "max_rating" => nil)
  end
end
