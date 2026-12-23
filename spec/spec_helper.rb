ENV["RAILS_ENV"] ||= 'test'

# Required modules
require 'rails/all'
require 'devise'
require 'devise/token_authenticatable'
require 'rspec/rails'
require 'timecop'
require 'pry'

# Required spec helper files
require 'support/rails_app/config/environment'
require 'support/helpers'
require 'support/integration'
require 'support/session_helper'

# factory_bot_rails has to be required after the test rails app
# as it sets the right application root path
require 'factory_bot_rails'

# Do not show migration output
ActiveRecord::Migration.verbose = false

# RSpec configuration
# See http://rubydoc.info/gems/rspec-core/RSpec/Core/Configuration
RSpec.configure do |config|
  config.use_transactional_fixtures       = true
  config.run_all_when_everything_filtered = true

  config.include FactoryBot::Syntax::Methods

  config.infer_spec_type_from_file_location!

  config.before(:suite) do
    # Do initial migration
    migration_paths = [File.expand_path("support/rails_app/db/migrate/", File.dirname(__FILE__))]

    if ActiveRecord::VERSION::MAJOR >= 7
      ActiveRecord::MigrationContext.new(migration_paths).migrate
    else
      # Rails 6 requires the schema migration class as second argument
      ActiveRecord::MigrationContext.new(migration_paths, ActiveRecord::SchemaMigration).migrate
    end
  end
end
