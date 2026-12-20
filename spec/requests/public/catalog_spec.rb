require "rails_helper"

RSpec.describe "Public catalog endpoints", type: :request do
  let(:json) { response.parsed_body }

  describe "GET /api/v1/positions/:id" do
    let!(:position) { create(:position, ordinal_number: 42, solution: "e4", description: "Opening") }

    it "finds a position by uuid" do
      get "/api/v1/positions/#{position.id}"

      expect(response).to have_http_status(:ok)
      expect(json).to include("id" => position.id, "ordinal_number" => 42, "fen" => position.fen,
                              "solution" => "e4", "description" => "Opening")
    end

    it "finds a position by ordinal number" do
      get "/api/v1/positions/42"

      expect(response).to have_http_status(:ok)
      expect(json["id"]).to eq(position.id)
    end

    it "returns 404 for unknown or malformed ids" do
      [ "43", SecureRandom.uuid, "abc", "99999999999999999999" ].each do |id|
        get "/api/v1/positions/#{id}"
        expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe "GET /api/v1/categories" do
    it "returns categories with subcategories and without descriptions" do
      category = create(:category, name: "Tactics", description: "Hidden")
      create(:subcategory, category: category, name: "Pins", ordinal_number: 1, description: "Hidden")
      create(:subcategory, category: category, name: "Forks", ordinal_number: 2)

      get "/api/v1/categories"

      expect(response).to have_http_status(:ok)
      expect(json.size).to eq(1)
      expect(json.first.keys).to match_array(%w[id name slug ordinal_number subcategories])
      expect(json.first["subcategories"].map { |s| s["name"] }).to eq(%w[Pins Forks])
      expect(json.first["subcategories"].first.keys).to match_array(%w[id name slug ordinal_number category_id])
    end
  end

  describe "GET /api/v1/categories/:uuid/subcategories" do
    let(:category) { create(:category) }

    it "returns only subcategories of the category" do
      own = create(:subcategory, category: category, description: "Desc")
      create(:subcategory)

      get "/api/v1/categories/#{category.id}/subcategories"

      expect(response).to have_http_status(:ok)
      expect(json.map { |s| s["id"] }).to eq([ own.id ])
      expect(json.first).to include("description" => "Desc")
    end

    it "returns 404 for unknown category" do
      get "/api/v1/categories/#{SecureRandom.uuid}/subcategories"
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "GET /api/v1/categories/:uuid/positions" do
    let(:category) { create(:category) }
    let(:subcategory) { create(:subcategory, category: category) }

    it "returns direct and subcategory positions, paginated" do
      direct = create(:position, ordinal_number: 1, direct_categories: [ category ])
      nested = create(:position, ordinal_number: 2, subcategories: [ subcategory ])
      create(:position, ordinal_number: 3)

      get "/api/v1/categories/#{category.id}/positions"

      expect(response).to have_http_status(:ok)
      expect(json["positions"].map { |p| p["id"] }).to eq([ direct.id, nested.id ])
      expect(json["pagination"]).to include("page" => 1, "count" => 2, "pages" => 1)
    end

    it "paginates by page param" do
      create_list(:position, 21, direct_categories: [ category ])

      get "/api/v1/categories/#{category.id}/positions", params: { page: 2 }

      expect(json["positions"].size).to eq(1)
      expect(json["pagination"]).to include("page" => 2, "count" => 21, "pages" => 2, "next" => nil)
    end

    it "returns 404 for unknown category" do
      get "/api/v1/categories/#{SecureRandom.uuid}/positions"
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "GET /api/v1/subcategories/:uuid/positions" do
    let(:subcategory) { create(:subcategory) }

    it "returns positions of the subcategory, paginated" do
      mine = create(:position, subcategories: [ subcategory ])
      create(:position)

      get "/api/v1/subcategories/#{subcategory.id}/positions"

      expect(response).to have_http_status(:ok)
      expect(json["positions"].map { |p| p["id"] }).to eq([ mine.id ])
      expect(json["pagination"]).to include("page" => 1, "count" => 1)
    end

    it "returns 404 for unknown subcategory" do
      get "/api/v1/subcategories/#{SecureRandom.uuid}/positions"
      expect(response).to have_http_status(:not_found)
    end
  end
end
