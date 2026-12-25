require "rails_helper"

RSpec.describe "Public taxonomy slug URLs", type: :request do
  let(:category) { create(:category, name: "Tactics") }
  let(:subcategory) { create(:subcategory, category: category, name: "Forks") }
  let(:level) { create(:level, name: "Beginner") }
  let!(:position) { create(:position, levels: [ level ], subcategories: [ subcategory ]) }

  it "accepts level slugs and UUIDs for position listings" do
    [ level.slug, level.id ].each do |identifier|
      get "/api/v1/levels/#{identifier}/positions"
      expect(response.parsed_body.fetch("positions").pluck("id")).to eq([ position.id ])
    end
  end

  it "resolves UUID-shaped taxonomy slugs before looking up a record id" do
    named_uuid = "11111111-1111-1111-1111-111111111111"
    special = create(:level, name: named_uuid, positions: [ position ])

    get "/api/v1/levels/#{special.slug}/positions"

    expect(response.parsed_body.fetch("positions").pluck("id")).to eq([ position.id ])
  end

  it "accepts category slugs for subcategory and position listings" do
    get "/api/v1/categories/#{category.slug}/subcategories"
    expect(response.parsed_body.pluck("id")).to eq([ subcategory.id ])

    get "/api/v1/categories/#{category.slug}/positions"
    expect(response.parsed_body.fetch("positions").pluck("id")).to eq([ position.id ])
  end

  it "scopes subcategory slugs to their category without exposing another category" do
    other = create(:subcategory, name: "Forks")
    get "/api/v1/categories/#{category.slug}/subcategories/#{subcategory.slug}/positions"
    expect(response.parsed_body.fetch("positions").pluck("id")).to eq([ position.id ])

    get "/api/v1/categories/#{other.category.slug}/subcategories/#{subcategory.slug}/positions"
    expect(response.parsed_body.fetch("positions")).to be_empty

    get "/api/v1/categories/#{category.slug}/subcategories/#{other.id}/positions"
    expect(response).to have_http_status(:not_found)
  end

  it "preserves the legacy UUID-only subcategory route" do
    get "/api/v1/subcategories/#{subcategory.id}/positions"
    expect(response.parsed_body.fetch("positions").pluck("id")).to eq([ position.id ])

    get "/api/v1/subcategories/#{subcategory.slug}/positions"
    expect(response).to have_http_status(:not_found)
  end
end
