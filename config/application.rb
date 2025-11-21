require_relative "boot"

require "rails"
require "logger"
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
require "active_storage/engine"
require "action_controller/railtie"
require "action_mailer/railtie"
require "action_view/railtie"

Bundler.require(*Rails.groups)

module BookLibraryApi
  class Application < Rails::Application
    config.load_defaults 6.1

    config.autoload_paths << Rails.root.join('app', 'services')
    config.eager_load_paths << Rails.root.join('app', 'services')

    config.assets.enabled = true
    config.assets.paths << Rails.root.join('app', 'assets', 'stylesheets')

    config.api_only = false
  end
end
