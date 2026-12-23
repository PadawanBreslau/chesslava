class LevelBlueprint < Blueprinter::Base
  identifier :id

  fields :name, :slug, :description, :ordinal_value, :min_rating, :max_rating
end
