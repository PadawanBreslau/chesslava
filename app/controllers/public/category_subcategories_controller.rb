module Public
  class CategorySubcategoriesController < BaseController
    def index
      subcategories = Category.find(params[:category_uuid]).subcategories.order(:name)
      render json: SubcategoryBlueprint.render(subcategories, view: :with_description)
    end
  end
end
