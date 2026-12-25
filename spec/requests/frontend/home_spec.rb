require "rails_helper"

RSpec.describe "Homepage", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:browser_headers) { { "Accept" => "text/html,application/xhtml+xml" } }
  let(:inertia_headers) { browser_headers.merge("X-Inertia" => "true", "X-Inertia-Version" => ViteRuby.digest) }

  it "serves the public homepage in Polish by default" do
    get root_path, headers: browser_headers

    expect(response).to have_http_status(:ok)
    document = Nokogiri::HTML(response.body)
    page = JSON.parse(document.at_css("script[data-page]").text)
    expect(document.at_css("html")["lang"]).to eq("pl")
    expect(page).to include("component" => "home/index",
                            "props" => include("locale" => "pl", "signedIn" => false, "version" => "1.0.0"))
    expect(document.text).to include("Chesslava, 2027", "Version 1.0.0")
  end

  StudioLocale::LANGUAGES.each do |locale|
    it "supports the #{locale} homepage language" do
      get root_path, params: { locale: locale }, headers: inertia_headers

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.fetch("props")).to include("locale" => locale)
    end
  end

  [ "unknown", "", [ "en" ], { language: "en" } ].each do |locale|
    it "falls back to Polish for an invalid locale #{locale.inspect}" do
      get root_path, params: { locale: locale }, headers: inertia_headers

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.dig("props", "locale")).to eq("pl")
    end
  end

  it "does not change guest Studio localization or subsequent homepage defaults" do
    get root_path, params: { locale: "fr" }, headers: inertia_headers
    get account_root_path, headers: inertia_headers
    expect(response.parsed_body.dig("props", "locale")).to eq("en")

    get root_path, headers: inertia_headers
    expect(response.parsed_body.dig("props", "locale")).to eq("pl")
  end

  it "keeps the homepage public without overwriting a signed-in account's preferences" do
    account = create(:account, preferred_language: "de")
    sign_in account

    get root_path, headers: inertia_headers
    expect(response.parsed_body.fetch("props")).to include("locale" => "pl", "signedIn" => true)

    get root_path, params: { locale: "el" }, headers: inertia_headers
    expect(response.parsed_body.dig("props", "locale")).to eq("el")
    expect(account.reload.preferred_language).to eq("de")

    get account_root_path, headers: inertia_headers
    expect(response.parsed_body.dig("props", "locale")).to eq("de")
  end
end
