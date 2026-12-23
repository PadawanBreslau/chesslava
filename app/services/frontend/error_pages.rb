module Frontend
  class ErrorPages < ActionDispatch::PublicExceptions
    ACTIONS = { "/404" => :not_found, "/500" => :internal_server_error }.freeze

    def call(env)
      request = ActionDispatch::Request.new(env)
      action = ACTIONS[request.path_info]
      return super unless action && browser_request?(request)

      render_page(action, env) || super
    end

    def not_found(env)
      request = ActionDispatch::Request.new(env.dup)
      request.set_header("action_dispatch.original_path", request.path_info)
      request.set_header("action_dispatch.original_request_method", request.request_method)
      request.formats # Resolve the original URL's format before rewriting the path.
      request.path_info = "/404"
      request.request_method = "GET"
      call(request.env)
    end

    private

    def browser_request?(request)
      original_path = request.get_header("action_dispatch.original_path").to_s
      request.get_header("action_dispatch.original_request_method") != "HEAD" &&
        original_path != "/api" && !original_path.start_with?("/api/") && request.format.html?
    end

    def render_page(action, env)
      ErrorsController.action(action).call(env.dup)
    rescue StandardError => error
      Rails.logger.error("Could not render the studio error page (#{error.class})")
      nil
    end
  end
end
