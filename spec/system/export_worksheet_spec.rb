require "rails_helper"

RSpec.describe "Exporting a printable worksheet", type: :system do
  include Warden::Test::Helpers

  let(:account) { create(:account) }
  let(:list) { create(:position_list, name: "Rook tactics", account: account) }

  before do
    driven_by(:selenium, using: :headless_chrome)
    login_as account, scope: :account
  end

  after do
    page.driver.quit
    Warden.test_reset!
  end

  it "updates the preview and download URL as worksheet options change" do
    list.positions << create(:position, solution: "1. e4 e5 2. Nf3")
    visit list_path(list)
    click_button "Export printable"

    within "dialog[open]" do
      expect(page).to have_text("Export “Rook tactics”")
      expect(page).to have_text("3 per row · PDF")
      expect(page).to have_css('g-chess-board[coordinates="hidden"]')
      expect(page).to have_text("Name:")
      expect(page).to have_text("Move:")
      expect(page).to have_no_text("1. e4 e5 2. Nf3")
      expect(page).to have_link("Export PDF")

      click_button "2", exact: true
      click_button "JPG", exact: true
      uncheck "Student name & date header"
      uncheck "Blank move line under boards"
      check "Board coordinates (a–h, 1–8)"
      check "Include answer key on a separate page"

      expect(page).to have_text("2 per row · JPG")
      expect(page).to have_css('g-chess-board[coordinates="outside"]')
      expect(page).to have_no_text("Name:")
      expect(page).to have_no_text("Move:")
      expect(page).to have_text("1. e4 e5 2. Nf3")
      download = URI.parse(find_link("Export JPG")[:href])
      expect(download.path).to eq(list_worksheet_path(list, format: :jpg))
      expect(Rack::Utils.parse_query(download.query)).to eq(
        "columns" => "2", "student_header" => "false", "writing_lines" => "false", "coordinates" => "true",
        "creator" => "false", "footer" => "false", "answer_key" => "true"
      )
      click_button "Cancel"
    end

    it "previews creator and footer settings when selected" do
      account.update!(creator_name: "Coach Example", printable_footer_note: "Write down your move.")
      list.positions << create(:position)
      visit list_path(list)
      click_button "Export printable"

      within "dialog[open]" do
        expect(page).to have_link("Export PDF")
        expect(page).to have_no_text("Coach Example")
        expect(page).to have_no_text("Write down your move.")
        check "Include creator details and logo"
        check "Include saved footer note"
        expect(page).to have_text("Coach Example")
        expect(page).to have_text("Write down your move.")
        expect(find_link("Export PDF")[:href]).to include("creator=true", "footer=true")
      end
    end

    expect(page).to have_no_css("dialog[open]")
  end

  it "disables printable export for an empty list" do
    visit list_path(list)

    expect(page).to have_button("Export printable", disabled: true)
  end
end
