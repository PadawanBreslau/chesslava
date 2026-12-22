module Frontend
  class SessionsController < Devise::SessionsController
    def new
      return super unless request.format.html?

      render inertia: "sessions/new", props: { alert: flash[:alert] }
    end
  end
end
