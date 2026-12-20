module Public
  class SubcategoryPositionsController < BaseController
    def index
      render_paginated(Subcategory.find(params[:subcategory_uuid]).positions)
    end
  end
end
