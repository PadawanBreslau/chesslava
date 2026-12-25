class PositionVote < ApplicationRecord
  belongs_to :position
  belongs_to :account

  validates :stars, numericality: { only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 5 }

  after_commit :recalculate_average, on: %i[create destroy]
  after_update_commit :recalculate_average_after_update, if: :saved_change_to_stars?

  private

  def recalculate_average
    RecalculatePositionAverageVoteJob.perform_later(position_id)
  end

  def recalculate_average_after_update
    recalculate_average
  end
end
