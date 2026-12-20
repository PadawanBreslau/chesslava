class CategoryBlueprint < Blueprinter::Base
  identifier :id

  fields :name, :slug, :ordinal_number

  view :with_subcategories do
    association :subcategories, blueprint: SubcategoryBlueprint do |category, _options|
      category.subcategories.sort_by(&:ordinal_number)
    end
  end
end
