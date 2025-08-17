# frozen_string_literal: true

require 'rails_helper'
require_relative '../../support/weather_mocks'

RSpec.describe Weather::WeatherService do
  include WeatherMocks::TestHelpers

  let(:service) { mock_weather_service }

  describe '#fetch_forecast' do
    before do
      Rails.cache.clear
    end

    it 'returns weather data for a ZIP code' do
      result = service.fetch_forecast('63367')

      expect(result).to be_a(Hash)
      expect(result[:cached]).to eq(false)
      expect(result[:current]).to include(:temperature, :temp_min, :temp_max, :description)
      expect(result[:forecast]).to be_an(Array)
      expect(result[:coordinates]).to include(:lat, :lon)
      expect(result[:coordinates][:lat]).to eq(39.1637)
      expect(result[:coordinates][:lon]).to eq(-94.8822)
    end

    it 'returns weather data for a city name' do
      result = service.fetch_forecast('London')

      expect(result).to be_a(Hash)
      expect(result[:cached]).to eq(false)
      expect(result[:current][:temperature]).to eq(59.0) # London is cooler
      expect(result[:current][:description]).to eq('overcast')
      expect(result[:coordinates]).to include(:lat, :lon)
      expect(result[:coordinates][:lat]).to eq(51.5074)
      expect(result[:coordinates][:lon]).to eq(-0.1278)
    end

    it 'caches results' do
      # Mock Rails.cache to track calls
      cache_data = {}
      allow(Rails.cache).to receive(:read) { |key| cache_data[key] }
      allow(Rails.cache).to receive(:write) { |key, value, options| cache_data[key] = value }

      # First call
      result1 = service.fetch_forecast('63367')
      expect(result1[:cached]).to eq(false)

      # Second call should be cached
      result2 = service.fetch_forecast('63367')
      expect(result2[:cached]).to eq(true)
      expect(result2[:current]).to eq(result1[:current])
    end

    it 'handles invalid locations gracefully' do
      expect {
        service.fetch_forecast('Invalid Location')
      }.to raise_error(/Could not determine location/)
    end
  end

  describe '#clear_cache' do
    it 'clears the weather cache' do
      # Mock Rails.cache.clear
      expect(Rails.cache).to receive(:clear).and_return(true)
      
      result = service.clear_cache
      expect(result).to be true
    end
  end
end