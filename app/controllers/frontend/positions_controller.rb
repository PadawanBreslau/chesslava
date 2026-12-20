module Frontend
  class PositionsController < InertiaController
    def show
      position = PositionFinder.call(params[:id])
      render inertia: "positions/show", props: { position: PositionBlueprint.render_as_hash(position) }
    end
  end
end
