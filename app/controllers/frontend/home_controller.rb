module Frontend
  class HomeController < InertiaController
    def index
      render inertia: "home/index", props: { version: Chesslava::Application::VERSION }
    end

    private

    def with_studio_locale(&action)
      locale = StudioLocale::LANGUAGES.include?(params[:locale]) ? params[:locale] : "pl"
      I18n.with_locale(locale, &action)
    end
  end
end
