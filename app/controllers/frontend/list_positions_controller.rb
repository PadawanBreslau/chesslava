module Frontend
  class ListPositionsController < StudioController
    before_action :authenticate_account!
    before_action :find_list, except: :add_to_lists

    def add_to_lists
      position = PositionFinder.call(params[:id])
      ids = params.expect(list_ids: []).uniq
      add_position_to_lists(position, ids)
      redirect_back_or_to account_root_path(target_list: ""), allow_other_host: false, status: :see_other
    end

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

    def add_position_to_lists(position, ids)
      PositionList.transaction do
        visible_lists.reorder(:id).lock.find(ids).each do |list|
          list.positions << position unless list.positions.exists?(position.id)
        end
      end
    end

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
