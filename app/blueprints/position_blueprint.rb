class PositionBlueprint < Blueprinter::Base
  identifier :id

  fields :ordinal_number, :fen, :solution, :player_white, :player_black,
         :place, :year, :description, :source
end
