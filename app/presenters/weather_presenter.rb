# frozen_string_literal: true

require 'ostruct'

class WeatherPresenter
  def initialize(result, address, include_forecast)
    @result = result
    @address = address
    @include_forecast = include_forecast
  end

  def present
    current = @result[:current]
    coords = @result[:coordinates] || {}
    
    OpenStruct.new(
      coordinates: build_coordinates(coords),
      current_weather: build_current_weather(current),
      forecast: build_forecast_data(current[:timezone_offset])
    )
  end

  private

  def build_coordinates(coords)
    OpenStruct.new(
      latitude: coords[:lat],
      longitude: coords[:lon],
      city: coords[:city],
      state: coords[:state],
      country: coords[:country] || 'US'
    )
  end

  def build_current_weather(current)
    OpenStruct.new(
      location: current[:location] || @address,
      temperature: current[:temperature],
      feels_like: current[:feels_like],
      humidity: current[:humidity],
      pressure: current[:pressure],
      weather_main: current[:weather_main] || current[:description]&.titleize || 'Clear',
      weather_description: current[:description] || 'clear sky',
      icon: current[:icon],
      wind_speed: current[:wind_speed],
      wind_direction: current[:wind_direction],
      clouds: current[:clouds],
      visibility: current[:visibility],
      sunrise: convert_to_local_time(current[:sunrise], current[:timezone_offset]),
      sunset: convert_to_local_time(current[:sunset], current[:timezone_offset]),
      timestamp: Time.current,
      temperature_display: "#{current[:temperature]}°F",
      wind_display: "#{current[:wind_speed]&.round(1)} mph",
      temp_min: current[:temp_min],
      temp_max: current[:temp_max]
    )
  end

  def build_forecast_data(timezone_offset)
    daily_summary = build_daily_summary(@result[:forecast])

    OpenStruct.new(
      location: @address,
      daily_summary: daily_summary,
      timestamp: Time.current
    )
  end

  def build_daily_summary(forecast_data)
    return [] unless @include_forecast && forecast_data

    forecast_data.map do |day|
      {
        date: day[:date].is_a?(String) ? Date.parse(day[:date]) : day[:date],
        high_temp: day[:temp_max],
        low_temp: day[:temp_min],
        weather_description: day[:description],
        icon: day[:icon]
      }
    end
  end

  def convert_to_local_time(utc_timestamp, timezone_offset)
    return nil unless utc_timestamp && timezone_offset
    Time.at(utc_timestamp).utc + timezone_offset.seconds
  end
end