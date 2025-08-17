require 'rails_helper'

RSpec.describe Geocoding::GeocodingService, type: :service do
  let(:mock_http_client) { instance_double(Geocoding::HttpClient) }
  let(:service) { described_class.new(http_client: mock_http_client) }
  
  describe '#geocode' do
    context 'with a 5-digit ZIP code' do
      let(:query) { '12345' }
      let(:zip_result) { ['12345', { lat: 40.7128, lon: -74.0060, city: 'New York', state: 'NY', country: 'US' }] }
      
      before do
        allow_any_instance_of(Geocoding::ZipGeocoder).to receive(:geocode).with(query).and_return(zip_result)
      end
      
      it 'uses ZipGeocoder for 5-digit codes' do
        expect(service.geocode(query)).to eq(zip_result)
      end
    end
    
    context 'with a city name' do
      let(:query) { 'New York, NY' }
      let(:direct_result) { ['new_york_ny', { lat: 40.7128, lon: -74.0060, city: 'New York', state: 'NY', country: 'US' }] }
      
      before do
        allow_any_instance_of(Geocoding::DirectGeocoder).to receive(:geocode).with(query).and_return(direct_result)
      end
      
      it 'uses DirectGeocoder for city names' do
        expect(service.geocode(query)).to eq(direct_result)
      end
    end
    
    context 'with 4-digit code (non-US)' do
      let(:query) { '2000' }
      let(:direct_result) { ['2000_location', { lat: -33.8688, lon: 151.2093, city: 'Sydney', state: 'NSW', country: 'AU' }] }
      
      before do
        allow_any_instance_of(Geocoding::DirectGeocoder).to receive(:geocode).with(query).and_return(direct_result)
      end
      
      it 'uses DirectGeocoder for non-US postal codes' do
        expect(service.geocode(query)).to eq(direct_result)
      end
    end
    
    context 'with 6-digit code' do
      let(:query) { '123456' }
      let(:direct_result) { ['123456_location', { lat: 45.0, lon: -75.0, city: 'Location', state: '', country: 'CA' }] }
      
      before do
        allow_any_instance_of(Geocoding::DirectGeocoder).to receive(:geocode).with(query).and_return(direct_result)
      end
      
      it 'uses DirectGeocoder for 6-digit codes' do
        expect(service.geocode(query)).to eq(direct_result)
      end
    end
  end
end