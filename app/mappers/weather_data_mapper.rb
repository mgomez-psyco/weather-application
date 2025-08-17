module Weather
  class WeatherDataMapper
    # Current weather from /weather endpoint
    def self.map_current_weather(data)
      result = {
        temperature: data.dig('main', 'temp'),
        temp_min: data.dig('main', 'temp_min'),
        temp_max: data.dig('main', 'temp_max'),
        feels_like: data.dig('main', 'feels_like'),
        humidity: data.dig('main', 'humidity'),
        pressure: data.dig('main', 'pressure'),
        description: data.dig('weather', 0, 'description'),
        weather_main: data.dig('weather', 0, 'main'),
        icon: data.dig('weather', 0, 'icon'),
        wind_speed: data.dig('wind', 'speed'),
        wind_direction: data.dig('wind', 'deg'),
        clouds: data.dig('clouds', 'all'),
        visibility: data['visibility'],
        sunrise: data.dig('sys', 'sunrise'),
        sunset: data.dig('sys', 'sunset'),
        location: "#{data['name']}, #{data.dig('sys', 'country')}",
        timezone_offset: data['timezone']
      }
      
      result
    end
  end
end