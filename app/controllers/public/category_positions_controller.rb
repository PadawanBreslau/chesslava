module Public
  class CategoryPositionsController < BaseController
    def index
      render_paginated(find_taxonomy(Category, params[:category_id]).positions)
    end
  end
end
