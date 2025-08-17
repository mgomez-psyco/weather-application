require_relative '../../processors/forecast_processor'

module Weather
  class DailyForecastService
    def initialize(http_client:)
      @http_client = http_client
    end

    def fetch(lat:, lon:, units: 'imperial')
      raw_data = @http_client.daily_forecast(lat: lat, lon: lon, units: units)
      
      # Process 5-day forecast data to extract daily summaries
      timezone_offset = raw_data.dig('city', 'timezone') || 0
      grouped_data = ForecastProcessor.group_by_day(raw_data, timezone_offset)
      result = ForecastProcessor.map_daily_forecasts(grouped_data)
      
      result
    end
  end
end