Rails.application.config.exceptions_app = ->(env) { Frontend::ErrorPages.new(Rails.public_path).call(env) }
