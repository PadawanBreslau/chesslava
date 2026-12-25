require "rails_helper"

RSpec.describe "Homepage", type: :system do
  include Warden::Test::Helpers

  let(:account) { create(:account) }

  before { driven_by(:selenium, using: :headless_chrome) }

  after do
    page.driver.quit
    Warden.test_reset!
  end

  it "introduces the site in Polish and links guests to the puzzle library" do
    visit root_path

    expect(page).to have_css("html[lang='pl']")
    expect(page).to have_css("h1", text: "Pracownia zadań szachowych dla trenerów.")
    expect(page).to have_text("wysoce konfigurowalne karty pracy w formacie PDF lub JPG")
    expect(page).to have_select("Język", selected: "Polski (PL)")
    expect(page).to have_field("E-mail", type: "email")
    expect(page).to have_field("Hasło", type: "password")
    expect(page).to have_css("footer", text: "Chesslava, 2027")
    expect(page).to have_css("footer", text: "Version 1.0.0")

    click_link "Przeglądaj bibliotekę zadań"
    expect(page).to have_current_path(account_root_path)
  end

  it "switches the introduction and login labels to English and Greek" do
    visit root_path
    select "English (EN)", from: "home-language"

    expect(page).to have_css("html[lang='en']")
    expect(page).to have_css("h1", text: "A puzzle workspace built for chess coaches.")
    expect(page).to have_select("Language", selected: "English (EN)")
    expect(page).to have_field("Password", type: "password")
    expect(page).to have_link("Browse puzzle library", href: "/positions")

    select "Ελληνικά (EL)", from: "home-language"
    expect(page).to have_css("html[lang='el']")
    expect(page).to have_css("h1", text: "Ένας χώρος εργασίας ασκήσεων για προπονητές σκακιού.")
    expect(page).to have_select("Γλώσσα", selected: "Ελληνικά (EL)")
  end

  it "submits the embedded login form through the existing account session flow" do
    visit root_path
    fill_in "E-mail", with: account.email
    fill_in "Hasło", with: attributes_for(:account).fetch(:password)

    click_button "Pokaż"
    expect(page).to have_field("Hasło", type: "text")
    click_button "Ukryj"
    expect(page).to have_field("Hasło", type: "password")

    click_button "Zaloguj się"
    expect(page).to have_current_path(account_root_path)
    expect(page).to have_button("Log out")
  end

  it "shows the existing login error when credentials are rejected" do
    visit root_path
    fill_in "E-mail", with: account.email
    fill_in "Hasło", with: "incorrect"
    click_button "Zaloguj się"

    expect(page).to have_css("[role='alert']", text: "Invalid email or password.")
    expect(page).to have_field("Password", type: "password")
    expect(page).to have_no_button("Log out")
  end

  it "keeps the library available without showing a login form to signed-in accounts" do
    login_as account, scope: :account
    visit root_path

    expect(page).to have_css("h1", text: "Pracownia zadań szachowych dla trenerów.")
    expect(page).to have_link("Przeglądaj bibliotekę zadań", href: "/positions")
    expect(page).to have_no_field("account[email]")
    expect(page).to have_no_field("account[password]")
  end
end
