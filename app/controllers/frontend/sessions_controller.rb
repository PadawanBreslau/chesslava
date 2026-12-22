module Frontend
  class SessionsController < Devise::SessionsController
    def new
      return super unless request.format.html?

      render inertia: "sessions/new", props: { alert: flash[:alert], locale: StudioLocale::DEFAULT }
    end
  end
end
