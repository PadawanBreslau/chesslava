Devise.setup do |config|
  require "devise/orm/active_record"

  config.case_insensitive_keys = [ :email ]
  config.strip_whitespace_keys = [ :email ]
  config.sign_out_all_scopes = false
  config.timeout_in = 1.hour
  config.stretches = 1 if Rails.env.test?
  config.lock_strategy = :failed_attempts
  config.maximum_attempts = 3
  config.unlock_strategy = :time
  config.unlock_in = 1.hour
end
