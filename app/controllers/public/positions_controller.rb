module Public
  class PositionsController < BaseController
    def index
      render_paginated(PositionsQuery.call(**filters))
    end

    def show
      render json: PositionBlueprint.render(PositionFinder.call(params[:id]), view: :detail)
    end

    private

    def filters
      { category: :category_ids, subcategory: :subcategory_ids, level: :level_ids }
        .transform_values { |key| list_param(key) }
        .compact_blank
    end

    def list_param(key)
      Array(params[key]).flat_map { |value| value.to_s.split(",") }.compact_blank
    end
  end
end
