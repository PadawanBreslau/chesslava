require "rails_helper"

RSpec.describe "Studio localization", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:account) { create(:account) }
  let(:browser_headers) { { "Accept" => "text/html,application/xhtml+xml" } }
  let(:inertia_headers) { browser_headers.merge("X-Inertia" => "true", "X-Inertia-Version" => ViteRuby.digest) }

  def props
    response.parsed_body.fetch("props")
  end

  it "applies a saved language on redirect and subsequent visits without affecting guests" do
    sign_in account
    patch settings_path, params: { settings: { preferred_language: "pl" } }, headers: inertia_headers
    follow_redirect!(headers: inertia_headers)

    expect(response.parsed_body).to include("clearHistory" => true)
    expect(props).to include("locale" => "pl", "settings" => include("preferred_language" => "pl"))

    get account_root_path, headers: browser_headers
    expect(Nokogiri::HTML(response.body).at_css("html")["lang"]).to eq("pl")

    sign_out account
    get account_root_path, headers: inertia_headers
    expect(props).to include("locale" => "en")
  end

  it "localizes worksheet tags by slug and keeps untranslated names and public taxonomy intact" do
    account.update!(preferred_language: "pl")
    sign_in account
    list = create(:position_list, account: account)
    position = create(:position)
    tactics = create(:category, name: "Tactics")
    custom = create(:category, name: "Drills")
    position.levels << create(:level, name: "Beginner", ordinal_value: 1)
    position.subcategories << create(:subcategory, name: "Forks", category: tactics)
    position.subcategories << create(:subcategory, name: "Forks", category: custom)
    list.positions << position

    get list_path(list), headers: inertia_headers
    expect(props).to include("levels" => [ "Początkujący" ])
    expect(props.fetch("subcategories")).to contain_exactly("Widełki", "Forks")

    get "/api/v1/categories", as: :json
    expect(response.parsed_body).to include(include("name" => "Tactics", "slug" => "tactics"))
  end

  it "returns validation messages in the current language and rejects unsupported languages" do
    account.update!(preferred_language: "pl")
    sign_in account

    patch settings_path, params: { settings: { preferred_language: "unknown" } }, headers: inertia_headers
    follow_redirect!(headers: inertia_headers)

    expect(account.reload.preferred_language).to eq("pl")
    expect(props.fetch("errors").fetch("preferred_language")).to include("ma niedozwoloną wartość")
  end

  it "shares the selected locale with the position page" do
    account.update!(preferred_language: "de")
    sign_in account

    get account_root_path, headers: inertia_headers

    expect(props.fetch("locale")).to eq("de")
  end

  it "translates the notation language without changing the saved preference" do
    account.update!(preferred_language: "pl")
    sign_in account

    get settings_path, headers: inertia_headers

    expect(props.fetch("locale")).to eq("pl")
    expect(account.reload.preferred_language).to eq("pl")
  end
end
