module Frontend
  class ListPositionsController < StudioController
    before_action :authenticate_account!
    before_action :find_membership

    def update
      @list.with_lock do
        raise ActiveRecord::RecordNotFound unless @list.visible?

        @list.positions << @position unless @list.positions.exists?(@position.id)
      end
      return_to_workspace
    end

    def destroy
      @list.with_lock do
        raise ActiveRecord::RecordNotFound unless @list.visible?

        @list.positions.delete(@position)
      end
      return_to_workspace
    end

    private

    def find_membership
      @list = PositionListFinder.call(visible_lists, params[:list_id])
      @position = PositionFinder.call(params[:id])
    end

    def return_to_workspace
      redirect_back_or_to list_path(@list), allow_other_host: false, status: :see_other
    end
  end
end
