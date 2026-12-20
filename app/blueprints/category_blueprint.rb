class CategoryBlueprint < Blueprinter::Base
  identifier :id

  fields :name, :slug

  view :with_subcategories do
    association :subcategories, blueprint: SubcategoryBlueprint do |category, _options|
      category.subcategories.sort_by(&:name)
    end
  end
end
