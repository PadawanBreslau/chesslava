class MeController < AuthenticatedController
  def show
    render json: AccountBlueprint.render(current_account)
  end
end
