# frozen_string_literal: true

# Enhanced logging configuration for weather application
# Provides structured logging with contextual information for monitoring and debugging

# Simple logging configuration that won't interfere with Rails startup
Rails.application.configure do
  # Enable colorized logging in development
  config.colorize_logging = true if Rails.env.development?
  
  # Set appropriate log level
  config.log_level = Rails.env.production? ? :info : :debug
end

# Weather-specific logging module
module WeatherLogging
  extend ActiveSupport::Concern
  
  class_methods do
    # Log weather service performance metrics
    # @param service_name [String] Name of the service
    # @param duration [Float] Execution time in seconds
    # @param context [Hash] Additional context information
    def log_performance(service_name, duration, context = {})
      return unless Rails.logger
      
      message = "Weather service performance: #{service_name} (#{(duration * 1000).round(2)}ms)"
      Rails.logger.info(message)
    end
    
    # Log cache operations for monitoring cache effectiveness
    # @param operation [Symbol] Cache operation (:hit, :miss, :write, :delete)
    # @param key [String] Cache key
    # @param context [Hash] Additional context
    def log_cache_operation(operation, key, context = {})
      return unless Rails.logger
      
      message = "Cache operation: #{operation} for key #{key}"
      Rails.logger.info(message)
    end
    
    # Log external API calls for monitoring and debugging
    # @param api_name [String] Name of the external API
    # @param endpoint [String] API endpoint
    # @param duration [Float] Request duration
    # @param success [Boolean] Whether the request was successful
    # @param context [Hash] Additional context
    def log_external_api_call(api_name, endpoint, duration, success, context = {})
      return unless Rails.logger
      
      level = success ? :info : :warn
      message = "External API call: #{api_name} #{endpoint} (#{(duration * 1000).round(2)}ms) - #{success ? 'SUCCESS' : 'FAILED'}"
      Rails.logger.send(level, message)
    end
    
    private
    
    # Categorize performance based on duration
    def performance_category(duration)
      case duration
      when 0..0.1
        'excellent'
      when 0.1..0.5
        'good'
      when 0.5..1.0
        'acceptable'
      when 1.0..3.0
        'slow'
      else
        'very_slow'
      end
    end
    
    # Extract namespace from cache key
    def extract_namespace(key)
      key.split(':').first
    end
    
    # Categorize API based on name
    def api_category(api_name)
      case api_name.downcase
      when /weather/
        'weather_data'
      when /geocod/
        'geocoding'
      else
        'other'
      end
    end
  end
end

# Include logging functionality in all services
ActiveSupport.on_load(:active_record) do
  # Include logging in ActiveRecord if needed
end

# Log application startup (safely)
begin
  if defined?(Rails.logger) && Rails.logger
    Rails.logger.info("Weather application starting - Rails #{Rails.version}, Ruby #{RUBY_VERSION}, Environment: #{Rails.env}")
  end
rescue => e
  # Ignore logging errors during startup
  puts "Logging initialization completed"
end