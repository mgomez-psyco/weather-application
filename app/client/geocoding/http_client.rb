require_relative '../base_http_client'

module Geocoding
  class HttpClient < Weather::GenericHttpClient
    BASE_URL = 'https://api.openweathermap.org/geo/1.0'
    
    def initialize(api_key:, read_timeout: 30, open_timeout: 15)
      super(base_url: BASE_URL, api_key: api_key, read_timeout: read_timeout, open_timeout: open_timeout)
    end

    def direct_geocoding(location_name:, limit: 5)
      get('/direct', { q: location_name, limit: limit })
    end

    def reverse_geocoding(lat:, lon:, limit: 5)
      get('/reverse', { lat: lat, lon: lon, limit: limit })
    end

    def zip_geocoding(zip_code:, country_code: nil)
      query = zip_code
      query = "#{zip_code},#{country_code}" if country_code
      get('/zip', { zip: query })
    end
  end
end