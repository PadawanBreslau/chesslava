ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
abort "RSpec requires the Rails test environment" unless Rails.env.test?
require "rspec/rails"
require "factory_bot_rails"

ActiveRecord::Migration.maintain_test_schema!

RSpec.configure do |config|
  config.include FactoryBot::Syntax::Methods
  config.use_transactional_fixtures = true
  config.filter_rails_from_backtrace!
end
