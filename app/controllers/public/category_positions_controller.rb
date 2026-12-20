module Public
  class CategoryPositionsController < BaseController
    def index
      render_paginated(Category.find(params[:category_uuid]).positions)
    end
  end
end
