Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Health check endpoints
  get "up" => "rails/health#show", as: :rails_health_check


  # Weather application routes using forecast views
  root "weather#index"
  
  # Form-based weather routes
  get "forecasts/new", to: "weather#index", as: :new_forecast  
  post "forecasts", to: "weather#show", as: :forecast
  delete "forecasts/cache", to: "weather#clear_cache", as: :clear_cache_forecast
  
  # JSON API endpoint
  get "weather/search", to: "weather#search"
  
  # Catch-all route for undefined paths - redirect to root
  match "*path", to: redirect("/"), via: :all
end
