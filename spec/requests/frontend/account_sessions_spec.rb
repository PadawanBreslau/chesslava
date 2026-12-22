require "rails_helper"

RSpec.describe "Account sessions", type: :request do
  include ActiveSupport::Testing::TimeHelpers

  let(:account) { create(:account) }
  let(:password) { attributes_for(:account).fetch(:password) }
  let(:browser_headers) { { "Accept" => "text/html,application/xhtml+xml" } }

  def sign_in(password:)
    post account_session_path, params: { account: { email: account.email, password: password } },
      headers: browser_headers
  end

  def inertia_page
    JSON.parse(Nokogiri::HTML(response.body).at_css("script[data-page]").text)
  end

  it "shows the sign-in page and displays Devise's error after a rejected login" do
    get new_account_session_path, headers: browser_headers
    expect(response).to have_http_status(:ok)
    expect(inertia_page).to include("component" => "sessions/new")

    sign_in(password: "incorrect")

    expect(inertia_page).to include("component" => "sessions/new")
    expect(inertia_page.dig("props", "alert")).to eq("Invalid email or password.")
    expect(request.session["warden.user.account.key"]).to be_nil
  end

  it "updates the navigation state after signing in and signing out" do
    get account_root_path, headers: browser_headers
    expect(inertia_page.dig("props", "signedIn")).to be(false)

    sign_in(password: password)
    expect(response).to redirect_to(account_root_path)
    follow_redirect!(headers: browser_headers)
    expect(inertia_page.dig("props", "signedIn")).to be(true)

    post destroy_account_session_path, params: { _method: "delete" }, headers: browser_headers
    expect(response).to have_http_status(:redirect)
    get account_root_path, headers: browser_headers
    expect(inertia_page.dig("props", "signedIn")).to be(false)
  end

  it "expires the account session after an hour without activity" do
    sign_in(password: password)

    travel 61.minutes do
      get api_v1_me_path, as: :json
      expect(response).to have_http_status(:unauthorized)
      expect(request.session["warden.user.account.key"]).to be_nil
    end
  end

  it "refreshes the inactivity window when the account makes a request" do
    sign_in(password: password)

    travel 59.minutes do
      get api_v1_me_path, as: :json
      expect(response).to have_http_status(:ok)
    end

    travel 61.minutes do
      get api_v1_me_path, as: :json
      expect(response).to have_http_status(:ok)
    end
  end
end
