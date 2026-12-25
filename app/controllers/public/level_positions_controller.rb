module Public
  class LevelPositionsController < BaseController
    def index
      render_paginated(find_taxonomy(Level, params[:level_id]).positions)
    end
  end
end
