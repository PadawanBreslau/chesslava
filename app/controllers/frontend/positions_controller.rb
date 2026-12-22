module Frontend
  class PositionsController < StudioController
    def index
      pagination, records = position_page(PositionsQuery.call)
      props = position_props(records, pagination).merge(page: page_number)
      render inertia: "positions/index", props: props.merge(target_list_props(records.map(&:id)))
    end

    def show
      position = PositionFinder.call(params[:id])
      props = { position: PositionBlueprint.render_as_hash(position) }
      render inertia: "positions/show", props: props.merge(target_list_props([ position.id ]))
    end

    private

    def target_list_props(position_ids)
      list = target_list
      { targetListId: list&.id, memberIds: list ? list.positions.where(id: position_ids).ids : [] }
    end

    def target_list
      return unless account_signed_in?
      return if params[:target_list] == ""

      visible_lists.find_by(id: params[:target_list].to_s) || visible_lists.first
    end
  end
end
