class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern
  
  rescue_from StandardError, with: :handle_standard_error
  rescue_from Net::HTTPError, with: :handle_http_error
  rescue_from Net::OpenTimeout, Net::ReadTimeout, Timeout::Error, with: :handle_timeout_error
  rescue_from SocketError, Errno::ECONNREFUSED, with: :handle_connection_error
  rescue_from JSON::ParserError, with: :handle_json_error

  private

  def handle_http_error(error)
    case error
    when Net::HTTPUnauthorized
      Rails.logger.error "HTTP Unauthorized: #{error.message}"
      flash.now[:alert] = "Invalid API key. Please check configuration."
    when Net::HTTPNotFound
      Rails.logger.warn "HTTP Not Found: #{error.message}"
      flash.now[:alert] = "Location not found. Please check the address and try again."
    when Net::HTTPTooManyRequests
      Rails.logger.warn "Rate limit exceeded: #{error.message}"
      flash.now[:alert] = "Too many requests. Please wait a moment and try again."
    when Net::HTTPServerError
      Rails.logger.error "Server error: #{error.message}"
      flash.now[:alert] = "Weather service is temporarily unavailable. Please try again in a few minutes."
    else
      # Check if it's a 404 error by message content or response code
      if error.message&.include?('Not Found') || error.message&.include?('404') || 
         (error.respond_to?(:response) && error.response&.code == '404')
        Rails.logger.warn "HTTP Not Found (generic): #{error.message}"
        flash.now[:alert] = "Location not found. Please check the address and try again."
      else
        Rails.logger.error "HTTP Error: #{error.message}"
        flash.now[:alert] = "Weather service error. Please try again."
      end
    end
    render_error_response
  end

  def handle_timeout_error(error)
    Rails.logger.warn "Request timeout: #{error.message}"
    flash.now[:alert] = "Request timed out. Please try again."
    render_error_response
  end

  def handle_connection_error(error)
    Rails.logger.error "Connection error: #{error.message}"
    flash.now[:alert] = "Cannot connect to weather service. Please try again later."
    render_error_response
  end

  def handle_json_error(error)
    Rails.logger.error "JSON parsing error: #{error.message}"
    flash.now[:alert] = "Unable to process weather data. Please try again."
    render_error_response
  end

  def handle_standard_error(error)
    Rails.logger.error "Unexpected error: #{error.class} - #{error.message}"
    Rails.logger.error error.backtrace.first(5).join('\n')
    flash.now[:alert] = "An unexpected error occurred. Please try again."
    render_error_response
  end

  def render_error_response
    respond_to do |format|
      format.html { render 'forecasts/new' }
      format.json { render json: { error: flash.now[:alert] }, status: :unprocessable_content }
    end
  end
end
