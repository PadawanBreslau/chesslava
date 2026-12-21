module Frontend
  class PositionsController < InertiaController
    def index
      page = [ params[:page].to_s.to_i, 1 ].max
      render inertia: "positions/index", props: { page: page }
    end

    def show
      position = PositionFinder.call(params[:id])
      render inertia: "positions/show", props: { position: PositionBlueprint.render_as_hash(position) }
    end
  end
end
