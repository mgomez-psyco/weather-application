# frozen_string_literal: true

# Simple logging configuration for weather application
# This is a minimal, safe logging setup

# Set log level based on environment
Rails.application.configure do
  config.log_level = Rails.env.production? ? :info : :debug
end

# Simple logging helper module
module SimpleWeatherLogging
  def self.log_info(message)
    Rails.logger&.info("[WEATHER] #{message}")
  rescue => e
    # Ignore logging errors
    puts "[WEATHER] #{message}"
  end
  
  def self.log_error(message)
    Rails.logger&.error("[WEATHER ERROR] #{message}")
  rescue => e
    # Ignore logging errors
    puts "[WEATHER ERROR] #{message}"
  end
end

puts "Simple logging configuration loaded"