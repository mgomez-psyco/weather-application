# frozen_string_literal: true

# Weather test mocks and helpers

# Test mocks for weather services
module WeatherMocks
  # Mock geocoding service for testing
  class MockGeocodingService
    def initialize(api_key: nil)
      @api_key = api_key
    end

    def geocode(query)
      # Return predictable test data
      case query
      when '63367'
        ['63367', { lat: 39.1637, lon: -94.8822, city: "Lee's Summit", state: 'MO', country: 'US' }]
      when 'London'
        ['london', { lat: 51.5074, lon: -0.1278, city: 'London', state: nil, country: 'GB' }]
      when 'Invalid Location'
        raise StandardError.new("Could not determine location for 'Invalid Location'")
      else
        cache_key = query.downcase.gsub(/\s+/, '_')
        [cache_key, { lat: 40.7128, lon: -74.0060, city: 'New York', state: 'NY', country: 'US' }] # Default to NYC
      end
    end
  end

  # Mock weather data service for testing
  class MockWeatherDataService
    def initialize(api_key: nil)
      @api_key = api_key
    end

    def fetch_weather(coords, cache_key = nil)
      # Return predictable test data based on coordinates
      base_data = if coords[:lat] == 39.1637 && coords[:lon] == -94.8822
        # Kansas City mock data
        kansas_city_weather_data
      elsif coords[:lat] == 51.5074 && coords[:lon] == -0.1278
        # London mock data
        london_weather_data
      else
        # Default mock data
        default_weather_data
      end
      
      # Return base weather data (coordinates will be added by WeatherService)
      base_data
    end

    def fetch_all(lat:, lon:)
      coords = { lat: lat, lon: lon }
      data = fetch_weather(coords)
      
      {
        current: data[:current],
        daily: data[:forecast],
        hourly: data[:next_hours]
      }
    end

    private

    def kansas_city_weather_data
      {
        current: {
          temperature: 72.0,
          temp_min: 65.0,
          temp_max: 78.0,
          feels_like: 74.0,
          humidity: 60,
          pressure: 30.1,
          description: 'partly cloudy',
          weather_main: 'Clouds',
          icon: '02d',
          wind_speed: 8.2,
          wind_direction: 180,
          clouds: 40,
          visibility: 9000,
          sunrise: Time.current.beginning_of_day.to_i + (6.5 * 3600),
          sunset: Time.current.beginning_of_day.to_i + (19 * 3600),
          location: "Lee's Summit, US",
          timezone_offset: -6 * 3600  # Central Time (UTC-6)
        },
        forecast: [
          { date: Date.current.to_s, temp_min: 65.0, temp_max: 78.0, description: 'partly cloudy' },
          { date: (Date.current + 1).to_s, temp_min: 62.0, temp_max: 75.0, description: 'sunny' },
          { date: (Date.current + 2).to_s, temp_min: 68.0, temp_max: 80.0, description: 'cloudy' },
          { date: (Date.current + 3).to_s, temp_min: 70.0, temp_max: 82.0, description: 'light rain' },
          { date: (Date.current + 4).to_s, temp_min: 66.0, temp_max: 76.0, description: 'clear sky' }
        ],
        next_hours: [
          { 
            time: (Time.current + 1.hour).strftime("%Y-%m-%d %H:00:00"), 
            temperature: 73.0, 
            feels_like: 75.0,
            humidity: 55,
            pressure: 30.0,
            description: 'partly cloudy',
            weather_main: 'Clouds',
            wind_speed: 6.5,
            wind_direction: 190,
            clouds: 35
          },
          { 
            time: (Time.current + 2.hours).strftime("%Y-%m-%d %H:00:00"), 
            temperature: 74.0, 
            feels_like: 76.0,
            humidity: 50,
            pressure: 30.1,
            description: 'partly cloudy',
            weather_main: 'Clouds',
            wind_speed: 7.2,
            wind_direction: 200,
            clouds: 30
          },
          { 
            time: (Time.current + 3.hours).strftime("%Y-%m-%d %H:00:00"), 
            temperature: 75.0, 
            feels_like: 77.0,
            humidity: 45,
            pressure: 30.1,
            description: 'sunny',
            weather_main: 'Clear',
            wind_speed: 8.0,
            wind_direction: 210,
            clouds: 10
          }
        ]
      }
    end

    def london_weather_data
      {
        current: {
          temperature: 59.0,  # London is cooler
          temp_min: 55.0,
          temp_max: 63.0,
          description: 'overcast',
          icon: '04d'
        },
        forecast: [
          { date: Date.current.to_s, temp_min: 55.0, temp_max: 63.0, description: 'overcast' },
          { date: (Date.current + 1).to_s, temp_min: 52.0, temp_max: 60.0, description: 'light rain' },
          { date: (Date.current + 2).to_s, temp_min: 48.0, temp_max: 58.0, description: 'cloudy' },
          { date: (Date.current + 3).to_s, temp_min: 50.0, temp_max: 61.0, description: 'partly cloudy' },
          { date: (Date.current + 4).to_s, temp_min: 53.0, temp_max: 64.0, description: 'sunny' }
        ],
        next_hours: [
          { time: (Time.current + 1.hour).strftime("%Y-%m-%d %H:00:00"), temperature: 60.0, description: 'overcast' },
          { time: (Time.current + 2.hours).strftime("%Y-%m-%d %H:00:00"), temperature: 61.0, description: 'light rain' },
          { time: (Time.current + 3.hours).strftime("%Y-%m-%d %H:00:00"), temperature: 58.0, description: 'cloudy' }
        ]
      }
    end

    def default_weather_data
      {
        current: {
          temperature: 68.0,
          temp_min: 60.0,
          temp_max: 75.0,
          description: 'clear sky',
          icon: '01d'
        },
        forecast: [
          { date: Date.current.to_s, temp_min: 60.0, temp_max: 75.0, description: 'clear sky' },
          { date: (Date.current + 1).to_s, temp_min: 58.0, temp_max: 73.0, description: 'sunny' },
          { date: (Date.current + 2).to_s, temp_min: 62.0, temp_max: 77.0, description: 'partly cloudy' },
          { date: (Date.current + 3).to_s, temp_min: 65.0, temp_max: 79.0, description: 'cloudy' },
          { date: (Date.current + 4).to_s, temp_min: 61.0, temp_max: 74.0, description: 'sunny' }
        ],
        next_hours: [
          { time: (Time.current + 1.hour).strftime("%Y-%m-%d %H:00:00"), temperature: 69.0, description: 'clear sky' },
          { time: (Time.current + 2.hours).strftime("%Y-%m-%d %H:00:00"), temperature: 70.0, description: 'sunny' },
          { time: (Time.current + 3.hours).strftime("%Y-%m-%d %H:00:00"), temperature: 71.0, description: 'sunny' }
        ]
      }
    end
  end

  # Test helper methods
  module TestHelpers
    def mock_weather_service
      geocoder = WeatherMocks::MockGeocodingService.new
      weather_client = WeatherMocks::MockWeatherDataService.new
      cache_service = Caching::WeatherCacheService.new
      Weather::WeatherService.new(geocoding_service: geocoder, weather_data_service: weather_client, cache_service: cache_service)
    end

    def mock_weather_controller_service
      mock_weather_service
    end
  end
end