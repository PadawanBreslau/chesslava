module Public
  class BaseController < ActionController::API
    include Pagy::Method

    rescue_from ActiveRecord::RecordNotFound, with: :render_not_found

    private

    def render_not_found
      render json: { error: "Not found" }, status: :not_found
    end

    def render_paginated(positions)
      pagination, records = pagy(:offset, positions.order(:ordinal_number))
      render json: { positions: PositionBlueprint.render_as_hash(records),
                     pagination: PaginationBlueprint.render_as_hash(pagination) }
    end
  end
end
