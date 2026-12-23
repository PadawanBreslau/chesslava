class ErrorsController < ActionController::Base
  def not_found
    render_error(:not_found)
  end

  def internal_server_error
    render_error(:internal_server_error)
  end

  private

  def render_error(status)
    render file: Rails.public_path.join("#{status == :not_found ? 404 : 500}.html"), status: status, layout: false
  end
end
