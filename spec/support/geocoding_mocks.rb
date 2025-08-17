# Geocoding test mocks and helpers

module GeocodingMocks
  class MockGeocodingHttpClient
    def initialize
      @responses = {}
    end
    
    def mock_response(path, params, response)
      key = [path, params]
      @responses[key] = response
    end
    
    def get(path, params = {})
      # Remove appid from params for matching since it's added by the client
      search_params = params.dup
      search_params.delete(:appid)
      
      key = [path, search_params]
      response = @responses[key]
      
      if response.nil?
        raise Weather::ApiError.new("No mock response configured for #{path} with #{search_params}", {})
      end
      
      if response.is_a?(Exception)
        raise response
      end
      
      response
    end
  end
  
  # Common mock responses
  MOCK_ZIP_RESPONSE = {
    'lat' => 40.7128,
    'lon' => -74.0060,
    'name' => 'New York',
    'state' => 'NY',
    'country' => 'US'
  }.freeze
  
  MOCK_DIRECT_RESPONSE = [
    {
      'lat' => 40.7128,
      'lon' => -74.0060,
      'name' => 'New York',
      'state' => 'New York',
      'country' => 'US'
    }
  ].freeze
  
  MOCK_EMPTY_RESPONSE = [].freeze
  
  def self.create_zip_client(zip: '12345', response: MOCK_ZIP_RESPONSE)
    client = MockGeocodingHttpClient.new
    client.mock_response('/zip', { zip: "#{zip},US" }, response)
    client
  end
  
  def self.create_direct_client(query: 'New York, NY', response: MOCK_DIRECT_RESPONSE)
    client = MockGeocodingHttpClient.new
    client.mock_response('/direct', { q: query, limit: 1 }, response)
    client
  end
  
  def self.create_error_client(error: Weather::ApiError.new('Test error', {}))
    client = MockGeocodingHttpClient.new
    # Mock any request to return the error
    allow(client).to receive(:get).and_raise(error)
    client
  end
end