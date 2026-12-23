require "rails_helper"

RSpec.describe "Frontend list actions", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:account) { create(:account) }
  let(:list) { create(:position_list, account: account) }
  let(:headers) { { "Accept" => "text/html,application/xhtml+xml", "X-Inertia" => "true", "X-Inertia-Version" => ViteRuby.digest } }

  it "does not include export data in the list page" do
    sign_in account

    get list_path(list), headers: headers

    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.fetch("props")).not_to have_key("worksheetBranding")
  end

  it "returns worksheet branding for the export preview" do
    account.update!(creator_name: "Coach Example", printable_footer_note: "Write down your move.")
    sign_in account

    get "/lists/#{list.id}/worksheet/branding", headers: { "Accept" => "application/json" }

    expect(response).to have_http_status(:ok)
    expect(response.parsed_body).to include(
      "details" => ["Coach Example"], "hasLogo" => false, "footer" => "Write down your move."
    )
  end
end
