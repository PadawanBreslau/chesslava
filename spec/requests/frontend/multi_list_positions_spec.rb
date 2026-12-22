require "rails_helper"

RSpec.describe "Adding a position to multiple worksheet lists", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:account) { create(:account) }
  let(:position) { create(:position) }
  let(:list) { create(:position_list, account: account) }
  let(:headers) { { "Accept" => "text/html", "X-Inertia" => "true", "X-Inertia-Version" => ViteRuby.digest } }

  it "requires sign-in" do
    post position_lists_path(position), params: { list_ids: [ list.id ] }, headers: headers

    expect(response).to redirect_to(new_account_session_path)
    expect(list.positions).to be_empty
  end

  context "when signed in" do
    before { sign_in account }

    it "keeps the target empty when explicitly cleared on either position view" do
      list.positions << position

      [ account_root_path, "/positions/#{position.id}" ].each do |url|
        get url, params: { target_list: "" }, headers: headers

        expect(response.parsed_body.fetch("props")).to include("targetListId" => nil, "memberIds" => [])
      end
    end

    it "adds to every selected list without duplicating existing memberships" do
      another_list = create(:position_list, account: account)
      unselected_list = create(:position_list, account: account)
      list.positions << position
      workspace = account_root_url(target_list: "")

      post position_lists_path(position), params: { list_ids: [ list.id, another_list.id, another_list.id ] },
           headers: headers.merge("Referer" => workspace)

      expect(response).to have_http_status(:see_other)
      expect(response).to redirect_to(workspace)
      expect(position.reload.position_lists).to contain_exactly(list, another_list)
      expect(unselected_list.positions).to be_empty
    end

    it "does not partially save a selection including a foreign or archived list" do
      foreign = create(:position_list)
      archived = create(:position_list, account: account, visible: false)
      get account_root_path, headers: headers

      [ foreign, archived ].each do |unavailable|
        post position_lists_path(position), params: { list_ids: [ list.id, unavailable.id ] }, headers: headers

        expect(response).to have_http_status(:not_found)
        expect(position.reload.position_lists).to be_empty
      end
    end
  end
end
