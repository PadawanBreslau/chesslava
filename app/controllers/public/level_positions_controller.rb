module Public
  class LevelPositionsController < BaseController
    def index
      render_paginated(Level.find(params[:level_uuid]).positions)
    end
  end
end
