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

    expect(page).to have_text("Average: 4.0 / 5 (1 votes)")
    expect(page).to have_link("Sign in to rate this position")
    expect(page).to have_no_button("Rate 4 stars")
  end

  it "lets an account submit and change a rating without creating another vote" do
    login_as account, scope: :account
    visit "/positions/#{position.id}"

    expect(page).to have_text("No ratings yet")
    click_button "Rate 3 stars"
    expect(page).to have_button("Rate 3 stars", pressed: true)
    expect(page).to have_text("Average: 3.0 / 5 (1 votes)")
    expect(position.position_votes.find_by!(account: account).stars).to eq(3)

    click_button "Rate 5 stars"
    expect(page).to have_button("Rate 5 stars", pressed: true)
    expect(page).to have_text("Average: 5.0 / 5 (1 votes)")
    expect(position.position_votes.where(account: account).count).to eq(1)

    visit "/positions/#{position.id}"
    expect(page).to have_button("Rate 5 stars", pressed: true)
  end
end
