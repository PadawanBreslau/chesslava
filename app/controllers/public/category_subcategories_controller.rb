module Public
  class CategorySubcategoriesController < BaseController
    def index
      subcategories = find_taxonomy(Category, params[:category_id]).subcategories
      render json: SubcategoryBlueprint.render(subcategories, view: :with_description)
    end
  end
end
