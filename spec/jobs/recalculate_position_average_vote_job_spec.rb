require "rails_helper"

RSpec.describe RecalculatePositionAverageVoteJob, type: :job do
  let(:position) { create(:position) }

  it "recalculates the persisted average after votes are created, changed, or removed" do
    first = create(:position_vote, position: position, stars: 1)
    second = create(:position_vote, position: position, stars: 4)
    described_class.perform_now(position.id)
    expect(position.reload.average_vote).to eq(2.5)

    first.update!(stars: 3)
    described_class.perform_now(position.id)
    expect(position.reload.average_vote).to eq(3.5)

    second.destroy!
    first.destroy!
    described_class.perform_now(position.id)
    expect(position.reload.average_vote).to be_nil
  end

  it "ignores jobs for positions that were deleted" do
    expect { described_class.perform_now(SecureRandom.uuid) }.not_to raise_error
  end

  it "rejects invalid stars and enforces one vote per account and position" do
    account = create(:account)
    vote = build(:position_vote, position: position, account: account, stars: 2.5)
    expect(vote).not_to be_valid

    create(:position_vote, position: position, account: account)
    expect { create(:position_vote, position: position, account: account) }
      .to raise_error(ActiveRecord::RecordNotUnique)
  end
end
