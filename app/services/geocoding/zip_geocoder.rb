require_relative '../../mappers/geocoding_data_mapper'

module Geocoding
    # ZipGeocoder handles USA ZIP code geocoding only
    # International postal codes are not supported by this geocoder
    # Use DirectGeocoder for international postal codes and addresses
    class ZipGeocoder
      def initialize(http_client:)
        @http_client = http_client
      end

      def geocode(zip)
        # This geocoder only works with US ZIP codes
        # The API call is hardcoded to 'US' country code
        data = @http_client.zip_geocoding(zip_code: zip, country_code: 'US')
        
        unless data['lat'] && data['lon']
          raise StandardError.new("Invalid US ZIP code: #{zip}. ZIP geocoding only supports 5-digit US ZIP codes.")
        end

        GeocodingDataMapper.map_geocoding_result(data, zip)
      end
    end
end