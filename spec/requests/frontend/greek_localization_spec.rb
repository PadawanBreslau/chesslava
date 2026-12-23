require "rails_helper"
require "open3"

RSpec.describe "Greek localization", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:account) { create(:account) }
  let(:browser_headers) { { "Accept" => "text/html,application/xhtml+xml" } }
  let(:inertia_headers) { browser_headers.merge("X-Inertia" => "true", "X-Inertia-Version" => ViteRuby.digest) }

  before { sign_in account }

  it "saves Greek and shares it on subsequent visits" do
    patch settings_path, params: { settings: { preferred_language: "el" } }, headers: inertia_headers
    follow_redirect!(headers: inertia_headers)

    expect(account.reload.preferred_language).to eq("el")
    expect(response.parsed_body.fetch("props")).to include("locale" => "el")
    get account_root_path, headers: browser_headers
    expect(Nokogiri::HTML(response.body).at_css("html")["lang"]).to eq("el")
  end

  it "localizes validation errors and preserves the saved language" do
    account.update!(preferred_language: "el")
    patch settings_path, params: { settings: { preferred_language: "unknown" } }, headers: inertia_headers
    follow_redirect!(headers: inertia_headers)

    expect(account.reload.preferred_language).to eq("el")
    expect(response.parsed_body.dig("props", "errors", "preferred_language")).to include("δεν είναι έγκυρη τιμή")
  end

  it "localizes worksheet tags while preserving custom names" do
    account.update!(preferred_language: "el")
    list = create(:position_list, account: account)
    position = create(:position)
    position.levels << create(:level, name: "Beginner", ordinal_value: 1)
    position.subcategories << create(:subcategory, name: "Forks", category: create(:category, name: "Tactics"))
    position.subcategories << create(:subcategory, name: "Forks", category: create(:category, name: "Drills"))
    list.positions << position

    get list_path(list), headers: inertia_headers
    props = response.parsed_body.fetch("props")
    expect(props.fetch("levels")).to eq([ "Αρχάριος" ])
    expect(props.fetch("subcategories")).to contain_exactly("Διπλές επιθέσεις", "Forks")
  end

  it "prints Greek worksheet labels" do
    account.update!(preferred_language: "el")
    list = create(:position_list, account: account)
    list.positions << create(:position)

    get list_worksheet_path(list, format: :pdf), params: { answer_key: true }
    text, error, status = Open3.capture3("pdftotext", "-layout", "-", "-", stdin_data: response.body, binmode: true)
    expect(status.success?).to be(true), error
    expect(text.force_encoding(Encoding::UTF_8)).to include("Όνομα:", "Παίζουν τα λευκά", "Λύσεις")
  end
end
