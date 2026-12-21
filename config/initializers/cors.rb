
# Allow the React frontend to communicate with Rails.
Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    # Allow both local React development addresses.
    origins "http://localhost:5173", "http://127.0.0.1:5173"

    resource "*",
      headers: :any,
      methods: [:get, :post, :put, :patch, :delete, :options, :head],
      credentials: false
  end
end
