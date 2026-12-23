require "rails_helper"

RSpec.describe "Studio error page playback", type: :system do
  before do
    driven_by(:selenium, using: :headless_firefox)
    allow(Rails.application).to receive(:env_config).and_wrap_original do |original|
      original.call.merge("action_dispatch.show_detailed_exceptions" => false, "action_dispatch.show_exceptions" => :all)
    end
  end

  it "plays a sample puzzle and resets the controls when changing boards on a 500 page" do
    allow(PositionFinder).to receive(:call).and_raise(ActiveRecord::ConnectionNotEstablished)

    visit "/positions/7"

    expect(page).to have_text("Pieces got knocked over.")
    starting_fen = find("g-chess-board")[:fen]
    click_button "Next move"
    expect(page).to have_css('g-chess-board [slot="a8"]')
    click_button "New position"
    expect(page).to have_no_css("g-chess-board [slot]")
    expect(page).to have_no_css("g-chess-board[fen='#{starting_fen}']")
    expect(page).to have_button("Next move", disabled: false)
  end
end
