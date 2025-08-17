require_relative '../../mappers/weather_data_mapper'

module Weather
  class CurrentWeatherService
    def initialize(http_client:)
      @http_client = http_client
    end

    def fetch(lat:, lon:, units: 'imperial')
      raw_data = @http_client.current_weather(lat: lat, lon: lon, units: units)
      WeatherDataMapper.map_current_weather(raw_data)
    end
  end
end