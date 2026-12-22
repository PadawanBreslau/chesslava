class PositionListBlueprint < Blueprinter::Base
  identifier :id

  fields :name, :slug, :description, :visible

  view :summary do
    field :position_count
  end
end
