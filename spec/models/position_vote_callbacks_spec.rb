require "rails_helper"

RSpec.describe PositionVote, type: :model do
  include ActiveJob::TestHelper

  self.use_transactional_tests = false

  before do
    @account = create(:account)
    @position = create(:position)
  end

  after do
    @position.destroy!
    @account.destroy!
  end

  it "enqueues average recalculation after creating, changing, and deleting a vote" do
    expect { @vote = create(:position_vote, position: @position, account: @account) }
      .to have_enqueued_job(RecalculatePositionAverageVoteJob).with(@position.id)

    expect { @vote.update!(stars: 5) }
      .to have_enqueued_job(RecalculatePositionAverageVoteJob).with(@position.id)

    expect { @vote.destroy! }
      .to have_enqueued_job(RecalculatePositionAverageVoteJob).with(@position.id)
  end
end
