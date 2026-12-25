require "rails_helper"

RSpec.describe "Studio settings", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:account) { create(:account) }
  let(:browser_headers) { { "Accept" => "text/html,application/xhtml+xml" } }
  let(:inertia_headers) do
    browser_headers.merge("X-Inertia" => "true", "X-Inertia-Version" => ViteRuby.digest)
  end
  let(:preferences) { { preferred_language: "pl", notation: "figurine", board_theme: "slate-blue" } }

  def props
    response.parsed_body.fetch("props")
  end

  it "requires an account to read or update settings or see a logo" do
    get settings_path, headers: browser_headers
    expect(response).to redirect_to(new_account_session_path)

    patch settings_path, params: { settings: preferences }, headers: browser_headers
    expect(response).to redirect_to(new_account_session_path)

    get logo_settings_path, headers: browser_headers
    expect(response).to redirect_to(new_account_session_path)
  end

  context "when signed in" do
    before { sign_in account }

    it "shows default preferences and empty creator information for a new account" do
      get settings_path, headers: inertia_headers

      expect(response.parsed_body.fetch("component")).to eq("settings/show")
      defaults = { "preferred_language" => "en", "notation" => "letters", "board_theme" => "terracotta" }
      expect(props.fetch("settings")).to include(defaults.merge("creator_name" => nil, "logo" => nil))
      expect(props.fetch("defaults")).to include(defaults)
    end

    it "persists changes submitted through the settings form" do
      patch settings_path, params: { settings: { creator_name: "Saved coach", board_theme: "walnut", position_grid_columns: 2 } },
        headers: inertia_headers

      expect(response).to redirect_to(settings_path)
      expect(account.reload).to have_attributes(creator_name: "Saved coach", board_theme: "walnut", position_grid_columns: 2)
    end

    it "rejects position grid columns outside the supported range" do
      patch settings_path, params: { settings: { position_grid_columns: 1 } }, headers: inertia_headers
      follow_redirect!(headers: inertia_headers)

      expect(props.fetch("errors")).to have_key("position_grid_columns")
      expect(account.reload.position_grid_columns).to eq(4)
    end

    it "allows an account to turn removal confirmations back on" do
      account.update!(no_confirmation_needed: true)
      post settings_path, params: { _method: "patch", settings: { no_confirmation_needed: "0" } },
        headers: inertia_headers
      follow_redirect!(headers: inertia_headers)

      expect(props.fetch("defaults").fetch("no_confirmation_needed")).to be(false)
      expect(props.fetch("settings").fetch("no_confirmation_needed")).to be(false)
      expect(account.reload.no_confirmation_needed).to be(false)
    end

    it "rejects a blank confirmation preference" do
      patch settings_path, params: { settings: { no_confirmation_needed: "" } }, headers: inertia_headers
      follow_redirect!(headers: inertia_headers)

      expect(props.fetch("errors")).to have_key("no_confirmation_needed")
      expect(account.reload.no_confirmation_needed).to be(false)
    end

    it "updates only the current account and shares board and notation preferences in the studio" do
      other = create(:account)
      creator = {
        creator_name: "Coach", creator_club: "Chess Club", creator_role: "Instructor",
        creator_contact: "coach@example.com", printable_footer_note: "Write down your solution."
      }

      post settings_path, params: { _method: "patch", settings: preferences.merge(creator, id: other.id, email: other.email) },
        headers: inertia_headers

      expect(response).to have_http_status(:see_other)
      expect(response).to redirect_to(settings_path)
      expect(account.reload).to have_attributes(preferences.merge(creator))
      expect(account.email).not_to eq(other.email)
      expect(other.reload).to have_attributes(board_theme: "terracotta", creator_name: nil)

      get account_root_path, headers: inertia_headers
      expect(props.fetch("studioPreferences")).to eq("notation" => "figurine", "board_theme" => "slate-blue")
      expect(props).not_to have_key("settings")
    end

    it "returns validation errors without saving any of the submitted changes" do
      patch settings_path, params: { settings: preferences.merge(board_theme: "unknown", creator_name: "Coach") },
        headers: inertia_headers
      follow_redirect!(headers: inertia_headers)

      expect(props.fetch("errors")).to have_key("board_theme")
      expect(account.reload).to have_attributes(board_theme: "terracotta", creator_name: nil)
    end

    it "uploads, serves privately, and removes an account logo" do
      svg = '<svg xmlns="http://www.w3.org/2000/svg" width="10" height="10"><rect width="10" height="10"/></svg>'
      upload = Rack::Test::UploadedFile.new(StringIO.new(svg), "image/svg+xml", original_filename: "logo.svg")
      post settings_path, params: { _method: "patch", settings: preferences.merge(logo: upload) }, headers: inertia_headers
      follow_redirect!(headers: inertia_headers)

      logo = props.fetch("settings").fetch("logo")
      expect(logo.fetch("name")).to eq("logo.svg")
      get logo.fetch("url")
      expect(response.media_type).to eq("image/svg+xml")
      expect(response.body).to eq(svg)
      expect(response.headers["Content-Security-Policy"]).to include("sandbox")
      expect(response.headers["Cache-Control"]).to include("no-store")

      sign_in create(:account)
      get logo.fetch("url")
      expect(response).to have_http_status(:not_found)

      sign_in account
      patch settings_path, params: { settings: { remove_logo: true } }, headers: inertia_headers
      expect(account.reload.logo).not_to be_attached
    end

    it "rejects uploads that aren't supported image types" do
      upload = Rack::Test::UploadedFile.new(StringIO.new("not an image"), "image/png", original_filename: "logo.png")
      patch settings_path, params: { settings: { logo: upload } }, headers: inertia_headers
      follow_redirect!(headers: inertia_headers)

      expect(props.fetch("errors")).to have_key("logo")
      expect(account.reload.logo).not_to be_attached
    end
  end
end
