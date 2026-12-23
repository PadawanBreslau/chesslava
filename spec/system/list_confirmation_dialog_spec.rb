require "rails_helper"

RSpec.describe "List confirmation dialogs", type: :system do
  include Warden::Test::Helpers

  let(:account) { create(:account) }
  let(:list) { create(:position_list, account: account, name: "Tactics practice") }
  let(:position) { create(:position) }

  before do
    driven_by(:selenium, using: :headless_chrome)
    list.positions << position
    login_as account, scope: :account
  end

  after do
    page.driver.quit
    Warden.test_reset!
  end

  it "explains the archive action and only archives after confirmation" do
    account.update!(no_confirmation_needed: true)
    visit list_path(list)
    click_button "Archive list"

    within "dialog[open]" do
      expect(page).to have_text("Archive “Tactics practice”? It will no longer appear in My lists.")
      click_button "Cancel"
    end
    expect(page).to have_no_css("dialog[open]")
    expect(list.reload).to be_visible

    click_button "Archive list"
    find("dialog[open] button", text: "Cancel").send_keys(:escape)
    expect(page).to have_no_css("dialog[open]")
    expect(list.reload).to be_visible

    click_button "Archive list"
    within("dialog[open]") { click_button "Confirm" }
    expect(page).to have_no_css("dialog[open]")
    expect(list.reload).not_to be_visible
    expect(list.positions).to exist(position.id)
  end

  it "explains which position and list are affected and respects cancel and confirm" do
    visit "/positions/#{position.id}?target_list=#{list.id}"
    click_button "Remove from list"

    within "dialog[open]" do
      expect(page).to have_text("You are about to remove position ##{position.ordinal_number} from “Tactics practice”.")
      click_button "Cancel"
    end
    expect(page).to have_no_css("dialog[open]")
    expect(list.positions).to exist(position.id)

    click_button "Remove from list"
    within("dialog[open]") { click_button "Confirm" }
    expect(page).to have_button("Add to list")
    expect(list.positions).not_to exist(position.id)
  end

  it "confirms removal in the library and list views" do
    visit account_root_path(target_list: list.id)
    find("button[aria-label='Remove position ##{position.ordinal_number} from list']").click
    within("dialog[open]") { click_button "Cancel" }
    expect(page).to have_no_css("dialog[open]")

    visit list_path(list)
    find("button[aria-label='Remove position ##{position.ordinal_number} from list']").click
    within("dialog[open]") { click_button "Confirm" }
    expect(page).to have_no_css("dialog[open]")
    expect(list.positions).not_to exist(position.id)
  end

  it "skips position removal confirmation when the account requests it" do
    account.update!(no_confirmation_needed: true)
    visit list_path(list)
    find("button[aria-label='Remove position ##{position.ordinal_number} from list']").click
    expect(page).to have_no_css("dialog[open]")
    expect(page).to have_no_css("button[aria-label='Remove position ##{position.ordinal_number} from list']")
    expect(list.positions).not_to exist(position.id)
  end
end
