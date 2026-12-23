module Frontend
  class ErrorsController < ActionController::Base
    layout "application"

    def not_found
      no_store
      render inertia: "errors/show", status: :not_found, props: { status: 404, positions: sample_positions }
    end

    def internal_server_error
      no_store
      retryable = request.get_header("action_dispatch.original_request_method") == "GET"
      render inertia: "errors/show", status: :internal_server_error, props: { status: 500, retryable: retryable }
    end

    private

    def sample_positions
      Position.where.not(solution: [ nil, "" ]).order(Arel.sql("RANDOM()")).limit(3).map do |position|
        position.slice(:id, :ordinal_number, :fen, :solution, :description)
      end
    rescue ActiveRecord::ActiveRecordError => error
      Rails.logger.warn("Could not load positions for the studio error page (#{error.class})")
      []
    end
  end
end
