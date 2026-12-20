module Public
  class PositionsController < BaseController
    UUID_FORMAT = /\A\h{8}-\h{4}-\h{4}-\h{4}-\h{12}\z/
    NUMBER_FORMAT = /\A\d+\z/

    def show
      render json: PositionBlueprint.render(find_position)
    end

    private

    def find_position
      case params[:id]
      when UUID_FORMAT then Position.find(params[:id])
      when NUMBER_FORMAT then Position.find_by!(ordinal_number: params[:id])
      else raise ActiveRecord::RecordNotFound
      end
    end
  end
end
