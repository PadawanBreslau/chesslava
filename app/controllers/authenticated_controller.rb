class AuthenticatedController < ActionController::Base
  protect_from_forgery with: :exception

  before_action :require_json_format
  before_action :authenticate_account!

  rescue_from ActiveRecord::RecordNotFound, with: :render_not_found

  private

  def require_json_format
    request.format = :json
  end

  def render_not_found
    render json: { error: "Not found" }, status: :not_found
  end

  def render_errors(record)
    render json: { errors: record.errors.full_messages }, status: :unprocessable_content
  end
end
