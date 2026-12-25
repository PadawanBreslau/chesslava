require "rails_helper"

RSpec.describe "Position voting", type: :system do
  include Warden::Test::Helpers

  let(:account) { create(:account) }
  let(:position) { create(:position) }

  before { driven_by(:selenium, using: :headless_chrome) }

  after do
    page.driver.quit
    Warden.test_reset!
  end

  it "shows the average to guests without showing voting controls" do
    create(:position_vote, position: position, stars: 4)
    visit "/positions/#{position.id}"

    expect(page).to have_text("Average: 4.0 / 5 · Votes: 1")
    expect(page).to have_css('[aria-label="Average rating: 4.0 / 5"]')
    expect(page).to have_link("Sign in to rate this position")
    expect(page).to have_no_css('button[aria-label="Rate 4 stars"]')
  end

  it "lets an account submit and change a rating without creating another vote" do
    login_as account, scope: :account
    visit "/positions/#{position.id}"

    expect(page).to have_text("No ratings yet")
    find('button[aria-label="Rate 3 stars"]').click
    expect(page).to have_css('button[aria-label="Rate 3 stars"][aria-pressed="true"]')
    expect(page).to have_text("Average: 3.0 / 5 · Votes: 1")
    expect(position.position_votes.find_by!(account: account).stars).to eq(3)

    find('button[aria-label="Rate 5 stars"]').click
    expect(page).to have_css('button[aria-label="Rate 5 stars"][aria-pressed="true"]')
    expect(page).to have_text("Average: 5.0 / 5 · Votes: 1")
    expect(position.position_votes.where(account: account).count).to eq(1)

    visit "/positions/#{position.id}"
    expect(page).to have_css('button[aria-label="Rate 5 stars"][aria-pressed="true"]')
  end
end
