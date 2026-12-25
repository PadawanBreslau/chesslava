module Frontend
  class PositionsController < StudioController
    FILTER_ID = /\A[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}\z/i

    def index
      filters = library_filters
      pagination, records = position_page(library_positions(filters))
      props = position_props(records, pagination).merge(page: page_number, filters: filters)
      render inertia: "positions/index", props: props.merge(target_list_props(records.map(&:id)))
    end

    def show
      position = PositionFinder.call(params[:id])
      props = { position: PositionBlueprint.render_as_hash(position, view: :detail),
                userVote: account_signed_in? ? position.position_votes.find_by(account: current_account)&.slice(:id, :stars) : nil,
                engines: PositionAnalysis.engines.keys }
      render inertia: "positions/show", props: props.merge(target_list_props([ position.id ]))
    end

    private

    def library_filters
      { levelId: filter_ids(:level_id).first,
        categoryIds: filter_ids(:category_ids),
        subcategoryIds: filter_ids(:subcategory_ids) }
    end

    def filter_ids(key)
      Array(params[key]).grep(FILTER_ID).map(&:downcase).uniq
    end

    def library_positions(filters)
      scope = PositionsQuery.call(level: filters[:levelId])
      motifs = motif_positions(filters)
      motifs ? scope.merge(motifs) : scope
    end

    def motif_positions(filters)
      categories, subcategories = filters.values_at(:categoryIds, :subcategoryIds)
      return if categories.empty? && subcategories.empty?

      category_matches(categories).or(subcategory_matches(subcategories))
    end

    def category_matches(ids)
      ids.empty? ? Position.none : Position.where(id: PositionsQuery.call(category: ids).select(:id))
    end

    def subcategory_matches(ids)
      ids.empty? ? Position.none : Position.where(id: PositionsQuery.call(subcategory: ids).select(:id))
    end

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
