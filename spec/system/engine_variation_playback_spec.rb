require "rails_helper"

RSpec.describe "Engine variation playback", type: :system do
  let(:position) do
    create(:position, fen: "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR b KQkq - 0 17", solution: "e5 Nf3 Nc6")
  end
  let(:engine) { Rails.root.join("engine", "test-engine") }
  let(:lines) { [ "e7e5 g1f3 b8c6", "d7d5 d2d4" ] }
  let(:evaluations) { [ { score: 0.75 }, { score: -1.25 } ] }

  before do
    driven_by(:selenium, using: :headless_chrome)
    allow(PositionAnalysis).to receive(:engines).and_return("test-engine" => engine)
    allow(PositionAnalysis).to receive(:call).with(engine, position.fen, "") do |&metadata|
      metadata&.call(evaluations)
      lines
    end
    visit "/positions/#{position.id}"
    click_button "Toggle engine"
    expect(page).to have_css('[role="status"] button', text: "17... e5")
  end

  after { page.driver.quit }

  it "numbers variations from their root and previews clicks without restarting analysis" do
    within '[role="status"]' do
      click_button "18. Nf3"
      expect(page).to have_css('button[aria-current="step"]', text: "18. Nf3")
    end
    expect(page).to have_css('g-chess-board [slot="f3"]')
    expect(page).to have_css('g-chess-board [slot="g1"]')

    click_button "Previous move"
    expect(page).to have_css('g-chess-board [slot="e5"]')
    within '[role="status"]' do
      expect(page).to have_css('button[aria-current="step"]', text: "17... e5")
      find_button("17... e5").send_keys(:right)
      expect(page).to have_css('button[aria-current="step"]', text: "18. Nf3")
      click_button "18. d4"
    end
    expect(page).to have_css('g-chess-board [slot="d4"]')
    expect(page).to have_css('g-chess-board [slot="d2"]')
    expect(PositionAnalysis).to have_received(:call).once
  end

  it "shows White-relative signed evaluations with blue and orange backgrounds" do
    within '[role="status"]' do
      expect(page).to have_css('span.bg-orange-100', text: "−0.75")
      expect(page).to have_css('span.bg-blue-100', text: "+1.25")
      expect(page).to have_css('span[title="Evaluation (White\'s perspective)"]', count: 2)
    end
  end

  it "resumes the original solution when engine preview is closed" do
    within('[role="status"]') { click_button "18. d4" }
    expect(page).to have_css('g-chess-board [slot="d4"]')

    click_button "Toggle engine"
    expect(page).to have_no_css("g-chess-board [slot]")
    click_button "Next move"
    expect(page).to have_css('g-chess-board [slot="e5"]')
  end

  context "with a mate score and a scoreless line" do
    let(:evaluations) { [ { mate: -3, score_bound: "upperbound" }, {} ] }

    it "distinguishes mate bounds from unknown evaluations" do
      within '[role="status"]' do
        expect(page).to have_css('span.bg-blue-100', text: "≥+M3")
        expect(page).to have_css('span[title="Evaluation (White\'s perspective)"]', count: 1)
      end
    end
  end
end
