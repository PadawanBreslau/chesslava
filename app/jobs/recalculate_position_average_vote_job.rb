class RecalculatePositionAverageVoteJob < ApplicationJob
  def perform(position_id)
    position = Position.find_by(id: position_id)
    return unless position

    position.with_lock do
      position.update!(average_vote: position.position_votes.average(:stars))
    end
  end
end
