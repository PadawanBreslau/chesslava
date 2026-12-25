module Public
  class BaseController < ActionController::API
    include Pagy::Method

    InvalidAverageVote = Class.new(StandardError)

    rescue_from ActiveRecord::RecordNotFound, with: :render_not_found

    private

    def render_not_found
      render json: { error: "Not found" }, status: :not_found
    end

    def find_taxonomy(scope, identifier)
      return scope.find_by(slug: identifier) || scope.find(identifier) if identifier.to_s.match?(PositionFinder::UUID_FORMAT)

      scope.find_by!(slug: identifier)
    end

    def render_paginated(positions)
      positions = PositionsQuery.call(relation: positions, min_average_vote: average_filter)
      pagination, records = pagy(:offset, positions.order(:ordinal_number))
      render json: { positions: PositionBlueprint.render_as_hash(records),
                     pagination: PaginationBlueprint.render_as_hash(pagination) }
    rescue InvalidAverageVote
      render json: { error: "Invalid min_average_vote" }, status: :bad_request
    end

    def average_filter
      return unless params.key?(:min_average_vote)

      value = BigDecimal(params[:min_average_vote].to_s)
      raise InvalidAverageVote unless value.finite? && value.between?(0, 5)

      value
    rescue ArgumentError, TypeError
      raise InvalidAverageVote
    end
  end
end
