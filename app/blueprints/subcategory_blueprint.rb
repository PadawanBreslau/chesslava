class SubcategoryBlueprint < Blueprinter::Base
  identifier :id

  fields :name, :slug, :ordinal_number, :category_id

  view :with_description do
    fields :description, :description_en
  end
end
