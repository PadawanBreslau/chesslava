require "rails_helper"

RSpec.describe "Position list membership", type: :system do
  include Warden::Test::Helpers

  let(:account) { create(:account) }
  let(:list) { create(:position_list, account: account) }
  let(:position) { create(:position) }

  before do
    driven_by(:selenium, using: :headless_chrome)
    login_as account, scope: :account
  end

  after do
    page.driver.quit
    Warden.test_reset!
  end

  it "shows the blue added state and keeps the position if removal is canceled" do
    visit "/positions/#{position.id}?target_list=#{list.id}"
    click_button "Add to list"
    expect(page).to have_css("button.bg-studio-secondary-container", text: "Remove from list")

    dismiss_confirm("Remove this position from the list?") { click_button "Remove from list" }
    expect(page).to have_button("Remove from list")
    expect(list.positions).to exist(position.id)

    accept_confirm("Remove this position from the list?") { click_button "Remove from list" }
    expect(page).to have_button("Add to list")
    expect(list.positions).not_to exist(position.id)
  end

  it "lets an account turn off confirmations and remove positions directly from a list" do
    list.positions << position

    visit settings_path
    expect(page).to have_unchecked_field("No confirmation needed")
    check "No confirmation needed"
    click_button "Save Changes"
    expect(page).to have_text("✓ Saved")

    visit account_root_path(target_list: list.id)
    expect(page).to have_css("button.bg-studio-secondary-container", text: "Added")

    visit list_path(list)
    remove_button = "button[aria-label='Remove position ##{position.ordinal_number} from list']"
    find(remove_button).click
    expect(page).to have_no_css(remove_button)
    expect(list.positions).not_to exist(position.id)
  end
end
