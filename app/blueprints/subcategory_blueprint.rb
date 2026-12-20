class SubcategoryBlueprint < Blueprinter::Base
  identifier :id

  fields :name, :slug, :category_id

  view :with_description do
    fields :description, :description_en
  end
end
