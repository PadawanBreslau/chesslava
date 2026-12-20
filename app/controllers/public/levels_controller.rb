module Public
  class LevelsController < BaseController
    def index
      render json: LevelBlueprint.render(Level.order(:ordinal_value))
    end
  end
end
