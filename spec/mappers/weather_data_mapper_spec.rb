require 'rails_helper'

RSpec.describe Weather::WeatherDataMapper do
  describe '.map_current_weather' do
    let(:api_response) do
      {
        'main' => {
          'temp' => 72.5,
          'temp_min' => 68.0,
          'temp_max' => 78.0,
          'feels_like' => 74.0,
          'humidity' => 60,
          'pressure' => 1013
        },
        'weather' => [
          {
            'description' => 'partly cloudy',
            'main' => 'Clouds',
            'icon' => '02d'
          }
        ],
        'wind' => {
          'speed' => 8.2,
          'deg' => 180
        },
        'clouds' => { 'all' => 40 },
        'visibility' => 9000,
        'sys' => {
          'sunrise' => 1234567890,
          'sunset' => 1234567920,
          'country' => 'US'
        },
        'name' => 'Kansas City',
        'timezone' => -21600
      }
    end

    it 'maps API response to weather data structure' do
      result = described_class.map_current_weather(api_response)

      expect(result).to include(
        temperature: 72.5,
        temp_min: 68.0,
        temp_max: 78.0,
        feels_like: 74.0,
        humidity: 60,
        pressure: 1013,
        description: 'partly cloudy',
        weather_main: 'Clouds',
        icon: '02d',
        wind_speed: 8.2,
        wind_direction: 180,
        clouds: 40,
        visibility: 9000,
        sunrise: 1234567890,
        sunset: 1234567920,
        location: 'Kansas City, US',
        timezone_offset: -21600
      )
    end

    it 'handles missing optional fields gracefully' do
      minimal_response = {
        'main' => { 'temp' => 70.0 },
        'weather' => [{}],
        'name' => 'Test City',
        'sys' => {}
      }

      result = described_class.map_current_weather(minimal_response)

      expect(result).to include(
        temperature: 70.0,
        location: 'Test City, '
      )
      expect(result[:wind_speed]).to be_nil
      expect(result[:description]).to be_nil
      expect(result[:icon]).to be_nil
    end
  end

end