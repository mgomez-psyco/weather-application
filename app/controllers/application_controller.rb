class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  rescue_from StandardError, with: :handle_standard_error
  
  # Handle client-side errors (4xx)
  rescue_from Net::HTTPUnauthorized,
              Net::HTTPNotFound,
              Net::HTTPTooManyRequests,
              with: :handle_client_error

  # Handle server-side errors (5xx)
  rescue_from Net::HTTPServerError, with: :handle_server_error

  private

  def handle_client_error(error)
    case error
    when Net::HTTPUnauthorized
      flash.now[:alert] = 'Invalid API key.'
      status = :unauthorized
    when Net::HTTPNotFound
      flash.now[:alert] = 'Location not found.'
      status = :not_found
    when Net::HTTPTooManyRequests
      flash.now[:alert] = 'Too many requests. Please wait.'
      status = :too_many_requests
    else
      flash.now[:alert] = 'Weather service error.'
      status = :bad_request
    end

    render_error_response(status)
  end

  def handle_server_error(error)
    Rails.logger.error "Server error: #{error.message}"
    flash.now[:alert] = 'Weather service unavailable. Please try again later.'
    render_error_response(:service_unavailable)
  end

  def handle_standard_error(error)
    Rails.logger.error "Unexpected error: #{error.class} - #{error.message}"
    flash.now[:alert] = "#{error.message}" 
    render_error_response
  end

  def render_error_response(status = :unprocessable_content)
    respond_to do |format|
      format.html { render 'forecasts/new', status: status }
      format.json { render json: { error: flash.now[:alert] }, status: status }
    end
  end
end
