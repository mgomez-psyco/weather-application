# frozen_string_literal: true

require 'rails_helper'
require_relative '../support/weather_mocks'

RSpec.describe WeatherController, type: :controller do
  include WeatherMocks::TestHelpers

  before do
    # Mock the weather service in the controller
    allow_any_instance_of(WeatherController).to receive(:initialize_weather_service) do |controller|
      controller.instance_variable_set(:@weather_service, mock_weather_controller_service)
    end
    Rails.cache.clear
  end

  describe 'GET #index' do
    it 'renders the new forecast form' do
      get :index
      expect(response).to be_successful
      expect(response).to render_template('forecasts/new')
    end
  end

  describe 'POST #show' do
    it 'displays weather data for valid address' do
      post :show, params: { address: '63367', forecast: 'true' }
      
      expect(response).to be_successful
      expect(response).to render_template('forecasts/show')
      expect(assigns(:weather_data)).to be_present
      expect(assigns(:address)).to eq('63367')
      expect(assigns(:include_forecast)).to be true
    end

    it 'shows error for blank address' do
      post :show, params: { address: '', forecast: 'true' }
      
      expect(response).to be_successful
      expect(response).to render_template('forecasts/new')
      expect(flash.now[:alert]).to eq('Please enter an address')
    end

    it 'always includes forecast regardless of parameter' do
      post :show, params: { address: 'London', forecast: 'false' }
      
      expect(assigns(:include_forecast)).to be true
    end


    it 'sets cached flag based on service response' do
      post :show, params: { address: 'London' }
      
      expect(assigns(:cached)).to eq(false) # First request should not be cached
    end
  end

  describe 'DELETE #clear_cache' do
    it 'clears cache and redirects' do
      delete :clear_cache
      
      expect(response).to redirect_to(root_path)
      expect(flash[:notice]).to eq('Weather cache cleared successfully')
    end

    it 'handles cache clearing errors gracefully' do
      allow(Rails.cache).to receive(:clear).and_raise(StandardError.new('Cache error'))
      
      delete :clear_cache
      
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to eq('Failed to clear weather cache')
    end
  end

  describe 'GET #search (JSON API)' do
    it 'returns JSON weather data' do
      get :search, params: { query: '63367' }, format: :json
      
      expect(response).to be_successful
      expect(response.content_type).to include('application/json')
      
      json_response = JSON.parse(response.body)
      expect(json_response).to include('current', 'forecast', 'cached')
    end

    it 'returns error for blank query' do
      get :search, params: { query: '' }, format: :json
      
      expect(response).to have_http_status(:bad_request)
      json_response = JSON.parse(response.body)
      expect(json_response['error']).to eq('Query parameter is required')
    end


    it 'handles service errors gracefully' do
      get :search, params: { query: 'Invalid Location' }, format: :json
      
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.content_type).to include('application/json')
      
      json_response = JSON.parse(response.body)
      expect(json_response).to have_key('error')
    end
  end

  describe 'private methods' do
    describe '#permitted_weather_params' do
      it 'permits address parameter' do
        params = ActionController::Parameters.new(address: 'London', other: 'not_allowed')
        controller.params = params
        
        permitted = controller.send(:permitted_weather_params)
        expect(permitted.keys).to contain_exactly('address')
      end
    end

    describe '#permitted_search_params' do
      it 'permits query parameter' do
        params = ActionController::Parameters.new(query: 'London', other: 'not_allowed')
        controller.params = params
        
        permitted = controller.send(:permitted_search_params)
        expect(permitted.keys).to contain_exactly('query')
      end
    end
  end
end