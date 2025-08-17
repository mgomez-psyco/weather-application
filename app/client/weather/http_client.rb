require_relative '../base_http_client'

module Weather
  class HttpClient < Weather::GenericHttpClient
    BASE_URL = 'https://api.openweathermap.org/data/2.5'
    
    def initialize(api_key:, read_timeout: 10, open_timeout: 5)
      super(base_url: BASE_URL, api_key: api_key, read_timeout: read_timeout, open_timeout: open_timeout)
    end

    def current_weather(lat:, lon:, units: 'imperial')
      get('/weather', { lat: lat, lon: lon, units: units })
    end

    def daily_forecast(lat:, lon:, units: 'imperial')
      get('/forecast', { lat: lat, lon: lon, units: units })
    end
  end
end

