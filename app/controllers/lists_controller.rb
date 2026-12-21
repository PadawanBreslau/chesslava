class ListsController < AuthenticatedController
  def index
    render json: PositionListBlueprint.render(visible_lists.order(:created_at))
  end

  def show
    render json: PositionListBlueprint.render(find_list)
  end

  def create
    list = current_account.position_lists.build(list_params)
    return render_errors(list) unless list.save

    render json: PositionListBlueprint.render(list), status: :created
  end

  def update
    list = find_list
    return render_errors(list) unless list.update(list_params)

    render json: PositionListBlueprint.render(list)
  end

  def archive
    list = find_list
    list.archive!
    render json: PositionListBlueprint.render(list)
  end

  private

  def visible_lists
    current_account.position_lists.visible
  end

  def find_list
    PositionListFinder.call(visible_lists, params[:id])
  end

  def list_params
    params.permit(:name, :description)
  end
end
