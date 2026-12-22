require "rails_helper"

RSpec.describe "Position List move playback", type: :system do
  include Warden::Test::Helpers

  let(:account) { create(:account) }
  let(:list) { create(:position_list, account: account) }
  let(:position) { create(:position, solution: "1. e4 e5 2. Nf3") }
  let(:other_position) { create(:position) }

  before do
    driven_by(:selenium, using: :headless_chrome)
    list.positions << [ position, other_position ]
    login_as account, scope: :account
    visit list_path(list)
  end

  after do
    page.driver.quit
    Warden.test_reset!
  end

  it "steps through the solution and highlights only the displayed move" do
    within find("li", text: "Position ##{position.ordinal_number}") do
      expect(page).to have_css('button[aria-label="Previous move"]:disabled')
      expect(page).to have_no_css("g-chess-board [slot]")

      find('button[aria-label="Next move"]').click
      expect(page).to have_css('g-chess-board [slot="e2"]')
      expect(page).to have_css('g-chess-board [slot="e4"]')
      expect(page).to have_text("Black to move")
      expect(page.evaluate_script("document.querySelector('g-chess-board').fen")).to include("4P3")

      find('button[aria-label="Final move"]').click
      expect(page).to have_css('button[aria-label="Next move"]:disabled')
      expect(page).to have_css('g-chess-board [slot="g1"]')
      expect(page).to have_css('g-chess-board [slot="f3"]')
      expect(page).to have_no_css('g-chess-board [slot="e4"]')

      find('button[aria-label="Previous move"]').click
      expect(page).to have_css('g-chess-board [slot="e7"]')
      expect(page).to have_css('g-chess-board [slot="e5"]')

      find('button[aria-label="Start position"]').click
      expect(page).to have_no_css("g-chess-board [slot]")
      expect(page).to have_css('button[aria-label="Start position"]:disabled')
    end

    within find("li", text: "Position ##{other_position.ordinal_number}") do
      expect(page).to have_css('button[aria-label="Next move"]:disabled')
      expect(page).to have_no_css("g-chess-board [slot]")
    end
  end
end
