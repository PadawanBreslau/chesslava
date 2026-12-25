module Frontend
  class StudioController < InertiaController
    include Pagy::Method

    inertia_share lists: -> { list_summaries }
    inertia_share studioPreferences: -> { current_account&.slice(:board_theme, :notation, :position_grid_columns) }
    inertia_share noConfirmationNeeded: -> { current_account&.no_confirmation_needed? || false }

    private

    def visible_lists
      current_account.position_lists.visible.order(:created_at, :id)
    end

    def list_summaries
      return [] unless account_signed_in?

      scope = visible_lists.left_joins(:positions).group(:id)
                           .select("position_lists.*, COUNT(positions.id) AS position_count")
      PositionListBlueprint.render_as_hash(scope, view: :summary)
    end

    def page_number
      [ params[:page].to_s.to_i, 1 ].max
    end

    def position_page(scope)
      pagination, records = pagy(:offset, scope.order(:ordinal_number), page: page_number)
      [ pagination, pagination.page > pagination.pages ? scope.none : records ]
    end

    def position_props(records, pagination)
      { positions: PositionBlueprint.render_as_hash(records),
        pagination: PaginationBlueprint.render_as_hash(pagination) }
    end
  end
end
