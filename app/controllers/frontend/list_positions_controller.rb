module Frontend
  class ListPositionsController < StudioController
    before_action :authenticate_account!
    before_action :find_list

    def update
      add_positions([ PositionFinder.call(params[:id]) ])
      return_to_workspace
    end

    def batch
      ids = params.expect(position_ids: []).uniq
      return head :bad_request if ids.size > 100

      add_positions(Position.find(ids))
      return_to_workspace
    end

    def destroy
      position = PositionFinder.call(params[:id])
      with_visible_list { @list.positions.delete(position) }
      return_to_workspace
    end

    private

    def find_list
      @list = PositionListFinder.call(visible_lists, params[:list_id])
    end

    def add_positions(positions)
      with_visible_list do
        existing_ids = @list.positions.where(id: positions.map(&:id)).ids
        @list.positions.concat(positions.reject { |position| existing_ids.include?(position.id) })
      end
    end

    def with_visible_list
      @list.with_lock do
        raise ActiveRecord::RecordNotFound unless @list.visible?

        yield
      end
    end

    def return_to_workspace
      redirect_back_or_to list_path(@list), allow_other_host: false, status: :see_other
    end
  end
end
