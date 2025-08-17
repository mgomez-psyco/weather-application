require_relative "boot"

# Load Rails components individually (excluding ActiveRecord for database-free app)
require "rails"
require "active_model/railtie"
require "action_controller/railtie"
require "action_view/railtie"
require "action_mailer/railtie"
require "rails/test_unit/railtie"
# Exclude ActiveRecord, ActionJob, ActionMailbox, ActionText, ActionCable

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module WeatherApp
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.0

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    config.autoload_lib(ignore: %w[assets tasks])

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    # config.time_zone = "Central Time (US & Canada)"
    # config.eager_load_paths << Rails.root.join("extras")
    
    # Add custom directories to autoload paths
    config.autoload_paths << Rails.root.join("app", "presenters")
    config.autoload_paths << Rails.root.join("app", "client")
    config.autoload_paths << Rails.root.join("app", "errors")
    config.autoload_paths << Rails.root.join("app", "handlers")
    config.autoload_paths << Rails.root.join("app", "mappers")
  end
end
