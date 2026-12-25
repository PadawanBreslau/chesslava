module Public
  class SubcategoryPositionsController < BaseController
    def index
      render_paginated(subcategory.positions)
    end

    private

    def subcategory
      return Subcategory.find(params[:subcategory_id]) unless params[:category_id]

      category = find_taxonomy(Category, params[:category_id])
      find_taxonomy(category.subcategories, params[:subcategory_id])
    end
  end
end
