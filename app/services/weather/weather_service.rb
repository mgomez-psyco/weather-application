require_relative '../caching/weather_cache_service'

module Weather
  class WeatherService
    def initialize(geocoding_service:, weather_data_service:, cache_service: nil)
      @geocoding_service = geocoding_service
      @weather_data_service = weather_data_service
      @cache_service = cache_service || Caching::WeatherCacheService.new
    end

    def fetch_forecast(query)
      cache_key, coords = @geocoding_service.geocode(query)

      cached_data = @cache_service.get(cache_key)
      return cached_data.merge(cached: true, coordinates: coords) if cached_data

      weather_data = @weather_data_service.fetch_all(lat: coords[:lat], lon: coords[:lon])
      fresh_data = transform_weather_data(weather_data)

      @cache_service.set(cache_key, fresh_data)
      fresh_data.merge(cached: false, coordinates: coords)
    end

    def clear_cache
      @cache_service.clear_all
      true
    end

    private

    def transform_weather_data(weather_data)
      {
        current: weather_data[:current],
        forecast: weather_data[:daily]
      }
    end
  end
end
