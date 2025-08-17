
require_relative '../presenters/weather_presenter'
require_relative '../builders/weather_service_builder'

class WeatherController < ApplicationController
  before_action :initialize_weather_service, except: [:index]

  # GET / - Shows the address input form
  def index
    render 'forecasts/new'
  end

  # POST /forecasts - Processes the form and shows weather forecast
  def show
    weather_params = permitted_weather_params
    address = weather_params[:address]
    include_forecast = true  # Always include forecast

    if address.blank?
      flash.now[:alert] = "Please enter an address"
      return render 'forecasts/new'
    end

    # Get weather data using the improved services (always fetches in Fahrenheit)
    result = @weather_service.fetch_forecast(address)
    
    # Transform the result to work with the views using presenter
    presenter = WeatherPresenter.new(result, address, include_forecast)
    @weather_data = presenter.present
    @address = address
    @include_forecast = include_forecast
    @cached = result[:cached]
    
    render 'forecasts/show'
  end

  # DELETE /forecasts/cache - Clears the weather cache
  def clear_cache
    begin
      Rails.cache.clear
      flash[:notice] = "Weather cache cleared successfully"
    rescue StandardError => e
      Rails.logger.error("Cache clear error: #{e.message}")
      flash[:alert] = "Failed to clear weather cache"
    end
    
    redirect_to root_path
  end

  # JSON API endpoint for direct access
  def search
    search_params = permitted_search_params
    query = search_params[:query]
    
    if query.blank?
      render json: { error: 'Query parameter is required' }, status: :bad_request and return
    end

    result = @weather_service.fetch_forecast(query)
    render json: result
  end

  private

  def permitted_weather_params
    params.permit(:address)
  end

  def permitted_search_params
    params.permit(:query)
  end

  def initialize_weather_service
    api_key = ENV['OPENWEATHERMAP_API_KEY']
    @weather_service = WeatherServiceBuilder.build(api_key)
  end
end