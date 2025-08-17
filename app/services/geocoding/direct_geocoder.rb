require_relative '../../mappers/geocoding_data_mapper'

module Geocoding
    # DirectGeocoder handles city names, addresses, and location searches
    # Does NOT support zip codes - use ZipGeocoder for US ZIP codes
    # Supports: city names, "city, state", "city, country", full addresses
    class DirectGeocoder
      def initialize(http_client:)
        @http_client = http_client
      end

      def geocode(address)
        data = @http_client.direct_geocoding(location_name: address, limit: 1)
        result = data.first
        
        unless result && result['lat'] && result['lon']
          raise StandardError.new("Location not found: #{address}. For zip codes, use 5-digit US ZIP format.")
        end

        GeocodingDataMapper.map_geocoding_result(result)
      end
    end
end
