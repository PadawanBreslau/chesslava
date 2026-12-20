module Public
  class PositionsController < BaseController
    UUID_FORMAT = /\A\h{8}-\h{4}-\h{4}-\h{4}-\h{12}\z/
    NUMBER_FORMAT = /\A\d+\z/

    def index
      render_paginated(PositionsQuery.call(**filters))
    end

    def show
      render json: PositionBlueprint.render(find_position)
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

    def find_position
      case params[:id]
      when UUID_FORMAT then Position.find(params[:id])
      when NUMBER_FORMAT then Position.find_by!(ordinal_number: params[:id])
      else raise ActiveRecord::RecordNotFound
      end
    end
  end
end
