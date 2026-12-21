
require_relative "boot"

require "rails/all"

# Load the gems listed in the Gemfile.
Bundler.require(*Rails.groups)

module ComIssue
  class Application < Rails::Application
    config.load_defaults 8.1

    config.autoload_lib(ignore: %w[assets tasks])

    # Allow the React frontend to communicate with Rails.
    config.middleware.insert_before 0, Rack::Cors do
      allow do
        # Allow both local React development addresses.
        origins "http://localhost:5173", "http://127.0.0.1:5173"

        resource "*",
          headers: :any,
          methods: [:get, :post, :put, :patch, :delete, :options, :head],
          credentials: false
      end
    end

    # Keep Rails in API-only mode.
    config.api_only = true
  end
end
