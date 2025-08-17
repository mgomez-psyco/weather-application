# weather/weather_data_service.rb
module Weather
  class WeatherDataService
    def initialize(current_service:, daily_service:)
      @current_service = current_service
      @daily_service = daily_service
    end

    def fetch_all(lat:, lon:)
      {
        current: @current_service.fetch(lat: lat, lon: lon),
        daily: @daily_service.fetch(lat: lat, lon: lon)
      }
    end
  end
end
