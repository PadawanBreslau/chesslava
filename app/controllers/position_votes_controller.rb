class PositionVotesController < AuthenticatedController
  def create
    position = PositionFinder.call(params[:id])
    vote = position.position_votes.create_or_find_by(account: current_account) do |record|
      record.stars = params[:stars]
    end
    return render_errors(vote) unless vote.persisted?

    created = vote.previously_new_record?
    return render_errors(vote) unless vote.update(stars: params[:stars])

    render json: PositionVoteBlueprint.render(vote), status: created ? :created : :ok
  end
end
