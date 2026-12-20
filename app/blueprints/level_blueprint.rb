class LevelBlueprint < Blueprinter::Base
  identifier :id

  fields :name, :slug, :description, :ordinal_value
end
