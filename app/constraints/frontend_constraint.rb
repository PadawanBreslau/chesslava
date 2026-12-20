class FrontendConstraint
  def self.matches?(request)
    request.headers["X-Inertia"].present? || request.accepts.first == Mime[:html]
  end
end
