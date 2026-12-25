require "rails_helper"

RSpec.describe "Readable studio URLs", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:account) { create(:account) }
  let(:list) { create(:position_list, account: account, name: "My Endgames") }
  let(:position) { create(:position, ordinal_number: 42) }
  let(:headers) { { "Accept" => "text/html,application/xhtml+xml", "X-Inertia" => "true", "X-Inertia-Version" => ViteRuby.digest } }

  before { sign_in account }

  it "uses a list slug and position number in generated paths" do
    expect(list_path(list)).to eq("/lists/my-endgames")
    expect(list_position_path(list, position)).to eq("/lists/my-endgames/positions/42")
    expect(position_lists_path(position)).to eq("/positions/42/lists")
  end

  it "selects a list by slug while keeping its id for membership data" do
    list.positions << position

    get "/positions/42", params: { target_list: list.slug }, headers: headers

    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.fetch("props")).to include("targetListId" => list.id, "memberIds" => [ position.id ])
  end

  it "redirects to a slug URL after creating a list" do
    post lists_path, params: { name: "My Endgames" }, headers: headers

    expect(response).to redirect_to("/lists/my-endgames")
  end

  it "accepts readable and old UUID paths for list membership" do
    put list_position_path(list, position), headers: headers
    expect(list.reload.positions).to contain_exactly(position)

    delete "/lists/#{list.id}/positions/#{position.id}", headers: headers
    expect(list.reload.positions).to be_empty
    expect(response).to redirect_to(list_path(list))
  end

  it "resolves UUID-shaped list slugs before trying an id" do
    named_uuid = "11111111-1111-1111-1111-111111111111"
    special = create(:position_list, account: account, name: named_uuid)

    get list_path(special), headers: headers

    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.fetch("props").fetch("list").fetch("id")).to eq(special.id)
  end

  it "uses a negative position number when a position has one" do
    negative = create(:position, ordinal_number: -5)

    get "/positions/#{negative.to_param}", headers: headers

    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.fetch("props").fetch("position").fetch("id")).to eq(negative.id)
  end
end
