module Public
  class CategoriesController < BaseController
    def index
      categories = Category.includes(:subcategories).order(:ordinal_number)
      render json: CategoryBlueprint.render(categories, view: :with_subcategories)
    end
  end
end
