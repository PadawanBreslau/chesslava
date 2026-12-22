class PositionListBlueprint < Blueprinter::Base
  identifier :id

  fields :name, :slug, :description, :visible
end
