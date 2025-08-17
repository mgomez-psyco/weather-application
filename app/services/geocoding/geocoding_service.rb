# geocoding/geocoding_service.rb
require_relative 'zip_geocoder'
require_relative 'direct_geocoder'

module Geocoding
  class GeocodingService
    def initialize(http_client:)
      @zip_geocoder = Geocoding::ZipGeocoder.new(http_client: http_client)
      @direct_geocoder = Geocoding::DirectGeocoder.new(http_client: http_client)
    end

    def geocode(query)
      # Only 5-digit US ZIP codes are supported by the ZIP geocoder
      # All other formats (city names, addresses, etc.) use the direct geocoder
      # Note: Direct geocoder does NOT support international postal codes as standalone queries
      if query =~ /^\d{5}$/ # US ZIP code check - 5 digits only (USA format)
        @zip_geocoder.geocode(query)
      else
        @direct_geocoder.geocode(query)
      end
    end
  end
end
