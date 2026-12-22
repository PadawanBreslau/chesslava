require "rails_helper"

RSpec.describe "Frontend worksheet lists", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:account) { create(:account) }
  let(:list) { create(:position_list, account: account) }
  let(:position) { create(:position) }
  let(:browser_headers) { { "Accept" => "text/html,application/xhtml+xml" } }
  let(:inertia_headers) do
    browser_headers.merge("X-Inertia" => "true", "X-Inertia-Version" => ViteRuby.digest)
  end
  def props
    response.parsed_body.fetch("props")
  end

  it "requires an account to view or change a list" do
    get list_path(list), headers: browser_headers
    expect(response).to redirect_to(new_account_session_path)

    put list_position_path(list, position), headers: browser_headers
    expect(response).to redirect_to(new_account_session_path)
    expect(list.reload.positions).to be_empty
  end

  it "keeps the public library and positions available to guests without exposing lists" do
    list.positions << position

    get "/positions", headers: inertia_headers
    expect(props).to include("lists" => [], "targetListId" => nil, "memberIds" => [])

    get "/positions/#{position.id}", headers: inertia_headers
    expect(props).to include("lists" => [], "targetListId" => nil, "memberIds" => [])
  end

  context "when signed in" do
    before { sign_in account }

    it "opens My lists with an empty state and opens the first list when available" do
      get lists_path, headers: inertia_headers
      expect(response.parsed_body).to include("component" => "lists/show")
      expect(props).to include("list" => nil, "lists" => [])

      list
      get lists_path, headers: inertia_headers
      expect(response).to redirect_to(list_path(list))
    end

    it "shows a list with its positions, count, and taxonomy without including other lists" do
      create(:position)
      create(:position_list)
      create(:position_list, account: account, visible: false)
      level = create(:level, name: "Intermediate")
      subcategory = create(:subcategory, name: "Forks")
      position.levels << level
      position.subcategories << subcategory
      list.positions << position

      get list_path(list.slug), headers: inertia_headers

      expect(props.fetch("list")).to include("id" => list.id)
      expect(props.fetch("lists")).to contain_exactly(include("id" => list.id, "position_count" => 1))
      expect(props.fetch("positions").pluck("id")).to eq([ position.id ])
      expect(props).to include("levels" => [ "Intermediate" ], "subcategories" => [ "Forks" ])
    end

    it "creates, edits, and archives a list without deleting its positions" do
      post lists_path, params: { name: "Endgames" }, headers: inertia_headers
      created = account.position_lists.find_by!(name: "Endgames")
      expect(response).to have_http_status(:see_other)
      expect(response).to redirect_to(list_path(created))

      patch list_path(created), params: { name: "Rook endgames", description: "Wednesday practice" }, headers: inertia_headers
      expect(response).to redirect_to(list_path(created))
      expect(created.reload).to have_attributes(name: "Rook endgames", description: "Wednesday practice")
      created.positions << position

      delete list_path(created), headers: inertia_headers
      expect(response).to redirect_to(lists_path)
      expect(created.reload).not_to be_visible
      expect(created.positions).to contain_exactly(position)
    end

    it "returns validation errors to the workspace where the form was submitted" do
      post lists_path, params: { name: "" }, headers: inertia_headers.merge("Referer" => account_root_url)
      expect(response).to redirect_to(account_root_path)

      follow_redirect!(headers: inertia_headers)
      expect(props.fetch("errors")).to have_key("name")
    end

    it "uses the selected target list and reports its membership on the library and detail views" do
      list.positions << position
      other_list = create(:position_list, account: account)

      get account_root_path, params: { target_list: other_list.id }, headers: inertia_headers
      expect(props).to include("targetListId" => other_list.id, "memberIds" => [])

      get "/positions/#{position.id}", params: { target_list: list.id }, headers: inertia_headers
      expect(props).to include("targetListId" => list.id, "memberIds" => [ position.id ])
    end

    it "adds and removes a position idempotently and redirects back to the workspace" do
      url = list_position_path(list, position)
      selection_url = account_root_url(target_list: list.id)

      2.times { put url, headers: inertia_headers.merge("Referer" => selection_url) }
      expect(response).to have_http_status(:see_other)
      expect(response).to redirect_to(selection_url)
      expect(list.reload.positions).to contain_exactly(position)

      2.times { delete url, headers: inertia_headers }
      expect(response).to redirect_to(list_path(list))
      expect(list.reload.positions).to be_empty
      expect(position.reload).to be_persisted
    end

    it "adds selected positions without duplicating existing memberships" do
      list.positions << position
      another_position = create(:position)

      post batch_list_positions_path(list), params: { position_ids: [ position.id, another_position.id, another_position.id ] }, headers: inertia_headers

      expect(response).to redirect_to(list_path(list))
      expect(list.reload.positions).to contain_exactly(position, another_position)
    end

    it "does not partially add a batch containing an unknown position" do
      post batch_list_positions_path(list), params: { position_ids: [ position.id, SecureRandom.uuid ] }, headers: inertia_headers

      expect(response).to have_http_status(:not_found)
      expect(list.reload.positions).to be_empty
    end

    it "does not expose foreign or archived lists through reads or writes" do
      foreign = create(:position_list)
      archived = create(:position_list, account: account, visible: false)
      get lists_path, headers: inertia_headers
      expect(response).to have_http_status(:ok)

      [ foreign, archived ].each do |unavailable|
        get list_path(unavailable), headers: inertia_headers
        expect(response).to have_http_status(:not_found)
        patch list_path(unavailable), params: { name: "Changed" }, headers: inertia_headers
        expect(response).to have_http_status(:not_found)
        delete list_path(unavailable), headers: inertia_headers
        expect(response).to have_http_status(:not_found)
        put list_position_path(unavailable, position), headers: inertia_headers
        expect(response).to have_http_status(:not_found)
        post batch_list_positions_path(unavailable), params: { position_ids: [ position.id ] }, headers: inertia_headers
        expect(response).to have_http_status(:not_found)
        delete list_position_path(unavailable, position), headers: inertia_headers
        expect(response).to have_http_status(:not_found)
      end
    end
  end
end
