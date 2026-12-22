require "rails_helper"

RSpec.describe "Frontend position filters", type: :request do
  let(:headers) do
    { "Accept" => "text/html", "X-Inertia" => "true", "X-Inertia-Version" => ViteRuby.digest }
  end
  let(:level) { create(:level) }
  let(:category) { create(:category) }
  let(:subcategory) { create(:subcategory) }

  it "combines level and motif filters without duplicating positions that match both motifs" do
    direct = create(:position, levels: [ level ], direct_categories: [ category ])
    nested = create(:position, levels: [ level ], subcategories: [ create(:subcategory, category: category) ])
    partial = create(:position, levels: [ level ], subcategories: [ subcategory ])
    both = create(:position, levels: [ level ], direct_categories: [ category ], subcategories: [ subcategory ])
    create(:position, direct_categories: [ category ])
    create(:position, levels: [ level ])

    get "/positions", headers: headers, params: {
      level_id: level.id, category_ids: [ category.id ], subcategory_ids: [ subcategory.id ]
    }

    props = response.parsed_body.fetch("props")
    expect(props.fetch("positions").pluck("id")).to eq([ direct.id, nested.id, partial.id, both.id ])
    expect(props.fetch("filters")).to eq(
      "levelId" => level.id, "categoryIds" => [ category.id ], "subcategoryIds" => [ subcategory.id ]
    )
  end

  it "filters before counting and paginating the library" do
    create_list(:position, 21)
    matching = create_list(:position, 21, subcategories: [ subcategory ])

    get "/positions", headers: headers, params: { subcategory_ids: [ subcategory.id ], page: 2 }

    props = response.parsed_body.fetch("props")
    expect(props.fetch("pagination")).to include("page" => 2, "count" => 21)
    expect(props.fetch("positions").pluck("id")).to eq([ matching.last.id ])
  end

  it "ignores malformed filter IDs" do
    position = create(:position)

    get "/positions", headers: headers, params: { level_id: "invalid", category_ids: [ "" ], subcategory_ids: [ "invalid" ] }

    props = response.parsed_body.fetch("props")
    expect(props.fetch("positions").pluck("id")).to eq([ position.id ])
    expect(props.fetch("filters")).to eq("levelId" => nil, "categoryIds" => [], "subcategoryIds" => [])
  end
end
