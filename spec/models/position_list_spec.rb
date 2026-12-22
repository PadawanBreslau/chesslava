require "rails_helper"

RSpec.describe PositionList, type: :model do
  it "generates a slug from the name and defaults to visible" do
    list = create(:position_list, name: "My Favourites")

    expect(list.slug).to be_present
    expect(list).to be_visible
  end

  it "requires a name and an account" do
    list = described_class.new

    expect(list).not_to be_valid
    expect(list.errors).to include(:name, :account)
  end

  it "keeps slugs unique per account only" do
    account = create(:account)
    create(:position_list, account: account, name: "Same")

    expect(build(:position_list, account: account, name: "Same")).not_to be_valid
    expect(build(:position_list, name: "Same")).to be_valid
  end

  it "contains positions" do
    list = create(:position_list)
    position = create(:position)
    list.positions << position

    expect(list.reload.positions).to eq([ position ])
    expect(position.position_lists).to eq([ list ])
  end

  it "archives and scopes visible lists" do
    visible = create(:position_list)
    archived = create(:position_list).tap(&:archive!)

    expect(archived).not_to be_visible
    expect(described_class.visible).to eq([ visible ])
  end
end
