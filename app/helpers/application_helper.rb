module ApplicationHelper
  # Convert OpenWeatherMap icon codes to emoji representation
  def weather_icon_emoji(icon_code)
    return '🌤️' if icon_code.blank?
    
    case icon_code
    when '01d' then '☀️'   # Clear sky day
    when '01n' then '🌙'   # Clear sky night
    when '02d' then '⛅'   # Few clouds day
    when '02n' then '☁️'   # Few clouds night
    when '03d', '03n' then '☁️'   # Scattered clouds
    when '04d', '04n' then '☁️'   # Broken clouds
    when '09d', '09n' then '🌦️'   # Shower rain
    when '10d' then '🌦️'   # Rain day
    when '10n' then '🌧️'   # Rain night
    when '11d', '11n' then '⛈️'   # Thunderstorm
    when '13d', '13n' then '❄️'   # Snow
    when '50d', '50n' then '🌫️'   # Mist/fog
    else '🌤️'  # Default
    end
  end
  
  # Get OpenWeatherMap icon URL
  def weather_icon_url(icon_code, size = '2x')
    return nil if icon_code.blank?
    "https://openweathermap.org/img/wn/#{icon_code}@#{size}.png"
  end
  
  # Get a descriptive title for the weather icon
  def weather_icon_title(icon_code)
    return 'Weather condition' if icon_code.blank?
    
    case icon_code
    when '01d' then 'Clear sky (day)'
    when '01n' then 'Clear sky (night)'
    when '02d' then 'Few clouds (day)'
    when '02n' then 'Few clouds (night)'
    when '03d', '03n' then 'Scattered clouds'
    when '04d', '04n' then 'Broken clouds'
    when '09d', '09n' then 'Shower rain'
    when '10d' then 'Rain (day)'
    when '10n' then 'Rain (night)'
    when '11d', '11n' then 'Thunderstorm'
    when '13d', '13n' then 'Snow'
    when '50d', '50n' then 'Mist'
    else 'Weather condition'
    end
  end
end
