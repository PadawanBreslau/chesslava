require "rails_helper"

RSpec.describe "Public search endpoints", type: :request do
  let(:json) { response.parsed_body }
  def ids
    response.parsed_body["positions"].map { |position| position["id"] }
  end

  describe "GET /api/v1/levels" do
    it "returns all levels ordered by ordinal value" do
      second = create(:level, name: "Second", ordinal_value: 2)
      first = create(:level, name: "First", ordinal_value: 1, description: "Easy")

      get "/api/v1/levels"

      expect(response).to have_http_status(:ok)
      expect(json.map { |level| level["id"] }).to eq([ first.id, second.id ])
      expect(json.first).to include("name" => "First", "slug" => "first", "ordinal_value" => 1, "description" => "Easy")
    end
  end

  describe "GET /api/v1/levels/:uuid/positions" do
    let(:level) { create(:level) }

    it "returns positions of the level, paginated" do
      mine = create(:position, levels: [ level ])
      create(:position)

      get "/api/v1/levels/#{level.id}/positions"

      expect(response).to have_http_status(:ok)
      expect(ids).to eq([ mine.id ])
      expect(json["pagination"]).to include("page" => 1, "count" => 1, "pages" => 1)
    end

    it "paginates by page param" do
      create_list(:position, 21, levels: [ level ])

      get "/api/v1/levels/#{level.id}/positions", params: { page: 2 }

      expect(json["positions"].size).to eq(1)
      expect(json["pagination"]).to include("page" => 2, "count" => 21, "pages" => 2)
    end

    it "returns 404 for unknown level" do
      get "/api/v1/levels/#{SecureRandom.uuid}/positions"
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "GET /api/v1/positions" do
    let(:level) { create(:level) }
    let(:category) { create(:category) }
    let(:subcategory) { create(:subcategory, category: category) }
    let!(:full) { create(:position, ordinal_number: 1, levels: [ level ], subcategories: [ subcategory ]) }
    let!(:direct) { create(:position, ordinal_number: 2, levels: [ level ], direct_categories: [ category ]) }
    let!(:level_only) { create(:position, ordinal_number: 3, levels: [ level ]) }
    let!(:other) { create(:position, ordinal_number: 4) }

    it "returns all positions paginated without filters" do
      get "/api/v1/positions"

      expect(ids).to eq([ full.id, direct.id, level_only.id, other.id ])
      expect(json["pagination"]).to include("count" => 4)
    end

    it "filters by each parameter" do
      get "/api/v1/positions", params: { level_ids: [ level.id ] }
      expect(ids).to eq([ full.id, direct.id, level_only.id ])

      get "/api/v1/positions", params: { category_ids: [ category.id ] }
      expect(ids).to eq([ full.id, direct.id ])

      get "/api/v1/positions", params: { subcategory_ids: [ subcategory.id ] }
      expect(ids).to eq([ full.id ])
    end

    it "requires a position to match all given criteria" do
      get "/api/v1/positions", params: { level_ids: [ level.id ], category_ids: [ category.id ], subcategory_ids: [ subcategory.id ] }

      expect(ids).to eq([ full.id ])
    end

    it "accepts comma separated lists" do
      second = create(:level)
      create(:position, ordinal_number: 5, levels: [ second ])

      get "/api/v1/positions", params: { level_ids: "#{level.id},#{second.id}" }

      expect(json["pagination"]).to include("count" => 4)
    end

    it "returns no positions for unknown ids" do
      get "/api/v1/positions", params: { level_ids: [ SecureRandom.uuid ] }

      expect(response).to have_http_status(:ok)
      expect(json["positions"]).to be_empty
    end
  end
end
