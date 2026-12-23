require "rails_helper"

RSpec.describe "Single position playback", type: :system do
  let(:position) do
    create(:position, fen: "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR b KQkq - 0 17", solution: "17... e5 18. Nf3 Nc6")
  end

  before { driven_by(:selenium, using: :headless_chrome) }

  after { page.driver.quit }

  it "numbers a Black-first line and navigates to clicked and adjacent moves" do
    visit "/positions/#{position.id}"

    first_move = find_button("17... e5", exact: true)
    second_move = find_button("18. Nf3", exact: true)
    second_move.click
    expect(second_move["aria-current"]).to eq("step")
    expect(page).to have_css('g-chess-board [slot="f3"]')

    second_move.send_keys(:left)
    expect(first_move["aria-current"]).to eq("step")
    expect(page).to have_css('g-chess-board [slot="e5"]')

    second_move.send_keys(:right)
    expect(second_move["aria-current"]).to eq("step")
  end

  it "loads and switches engines for the current board only while enabled" do
    first = Rails.root.join("engine", "first")
    second = Rails.root.join("engine", "second")
    allow(PositionAnalysis).to receive(:engines).and_return("first" => first, "second" => second)
    expect(PositionAnalysis).to receive(:call).with(first, position.fen, "e7e5").and_return([ "g1f3" ])
    expect(PositionAnalysis).to receive(:call).with(second, position.fen, "e7e5").and_return([ "d2d4" ])

    visit "/positions/#{position.id}"
    click_button "17... e5"
    click_button "Toggle engine"
    expect(page).to have_css('[role="status"] li', text: "Nf3")

    select "second", from: "Engine"
    expect(page).to have_css('[role="status"] li', text: "d4")
    click_button "Toggle engine"
    expect(page).to have_no_css('[role="status"] li')
  end
end
