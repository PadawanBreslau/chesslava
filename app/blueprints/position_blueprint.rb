class PositionBlueprint < Blueprinter::Base
  identifier :id

  fields :ordinal_number, :fen, :solution, :player_white, :player_black,
         :place, :year, :description, :source

  field :average_vote do |position|
    position.average_vote&.to_f
  end

  view :detail do
    association :position_votes, name: :votes, blueprint: PositionVoteBlueprint
  end
end
