# frozen_string_literal: true

require_relative '../client/weather/http_client'
require_relative '../client/geocoding/http_client'
require_relative '../services/weather/current_weather_service'
require_relative '../services/weather/daily_forecast_service'
require_relative '../services/geocoding/geocoding_service'
require_relative '../services/weather/weather_data_service'
require_relative '../services/weather/weather_service'

class WeatherServiceBuilder
  def self.build(api_key, timeout_config: {})
    validate_api_key!(api_key)
    
    # Configure timeouts
    read_timeout = timeout_config[:read_timeout] || 10
    open_timeout = timeout_config[:open_timeout] || 5
    
    # Initialize HTTP clients with error handling
    weather_http_client = Weather::HttpClient.new(
      api_key: api_key,
      read_timeout: read_timeout,
      open_timeout: open_timeout
    )
    geocoding_http_client = Geocoding::HttpClient.new(
      api_key: api_key,
      read_timeout: read_timeout,
      open_timeout: open_timeout
    )
    
    # Initialize individual weather services
    current_service = Weather::CurrentWeatherService.new(http_client: weather_http_client)
    daily_service = Weather::DailyForecastService.new(http_client: weather_http_client)
    
    # Initialize coordinating services
    geocoder = Geocoding::GeocodingService.new(http_client: geocoding_http_client)
    weather_client = Weather::WeatherDataService.new(
      current_service: current_service,
      daily_service: daily_service
    )
    
    # Build and return the main weather service
    Weather::WeatherService.new(
      geocoding_service: geocoder,
      weather_data_service: weather_client,
      cache_service: Caching::WeatherCacheService.new
    )
  end
  
  private_class_method def self.validate_api_key!(api_key)
    if api_key.blank?
      raise StandardError.new(
        "OpenWeatherMap API key not configured. Please set the OPENWEATHERMAP_API_KEY environment variable."
      )
    end
  end
end