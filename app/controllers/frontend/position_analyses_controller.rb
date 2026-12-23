module Frontend
  class PositionAnalysesController < StudioController
    rate_limit to: 30, within: 1.minute, only: :create

    def create
      position = PositionFinder.call(params[:id])
      engine = PositionAnalysis.engines[params[:engine]]
      return head :unprocessable_content unless engine

      render json: analysis_payload(engine, position)
    rescue PositionAnalysis::InvalidPosition
      head :unprocessable_content
    rescue PositionAnalysis::Busy
      head :conflict
    rescue PositionAnalysis::Unavailable
      head :service_unavailable
    end

    private

    def analysis_payload(engine, position)
      payload = {}
      payload[:lines] = PositionAnalysis.call(engine, position.fen, params[:moves]) do |evaluations|
        payload[:evaluations] = evaluations
      end
      payload
    end
  end
end
