require "rails_helper"

RSpec.describe "Frontend list actions", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:account) { create(:account) }
  let(:list) { create(:position_list, account: account) }
  let(:headers) { { "Accept" => "text/html,application/xhtml+xml", "X-Inertia" => "true", "X-Inertia-Version" => ViteRuby.digest } }

  it "includes worksheet branding for the list export preview" do
    sign_in account

    get list_path(list), headers: headers

    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.fetch("props")).to include(
      "worksheetBranding" => { "details" => [], "hasLogo" => false, "footer" => nil }
    )
  end
end
