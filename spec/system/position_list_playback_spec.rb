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

  after { Warden.test_reset! }

  it "steps through the solution and highlights only the displayed move" do
    within find("li", text: "Position ##{position.ordinal_number}") do
      expect(page).to have_button("Previous move", disabled: true)
      expect(page).to have_no_css("g-chess-board [slot]")

      click_button "Next move"
      expect(page).to have_css('g-chess-board [slot="e2"]')
      expect(page).to have_css('g-chess-board [slot="e4"]')
      expect(page).to have_text("Black to move")

      click_button "Final move"
      expect(page).to have_button("Next move", disabled: true)
      expect(page).to have_css('g-chess-board [slot="g1"]')
      expect(page).to have_css('g-chess-board [slot="f3"]')
      expect(page).to have_no_css('g-chess-board [slot="e4"]')

      click_button "Previous move"
      expect(page).to have_css('g-chess-board [slot="e7"]')
      expect(page).to have_css('g-chess-board [slot="e5"]')

      click_button "Start position"
      expect(page).to have_no_css("g-chess-board [slot]")
      expect(page).to have_button("Start position", disabled: true)
    end

    within find("li", text: "Position ##{other_position.ordinal_number}") do
      expect(page).to have_button("Next move", disabled: true)
      expect(page).to have_no_css("g-chess-board [slot]")
    end
  end
end
