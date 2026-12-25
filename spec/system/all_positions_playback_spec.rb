require "rails_helper"

RSpec.describe "All Positions move playback", type: :system do
  let!(:position) { create(:position, ordinal_number: 100_001, solution: "1. e4 e5", average_vote: 3.5) }
  let!(:other_position) { create(:position, ordinal_number: 100_002, solution: "1. d4 d5") }

  before { driven_by(:selenium, using: :headless_chrome) }

  after { page.driver.quit }

  it "previews moves independently without leaving the library grid" do
    visit account_root_path

    within find("main li", text: "Position ##{position.ordinal_number}") do
      expect(page).to have_css('[aria-label="Average rating: 3.5 / 5"]')
    end

    within find("main li", text: "Position ##{position.ordinal_number}") do
      find('button[aria-label="e4"]').click
      expect(page).to have_css('g-chess-board [slot="e2"]')
      expect(page).to have_css('g-chess-board [slot="e4"]')
    end

    within find("main li", text: "Position ##{other_position.ordinal_number}") do
      expect(page).to have_no_css("g-chess-board [slot]")
      expect(page).to have_css('button[aria-label="Next move"]:enabled')
    end

    expect(page).to have_current_path(account_root_path)
  end
end
