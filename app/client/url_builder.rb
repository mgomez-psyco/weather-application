require 'uri'

module Weather
  class UrlBuilder
    def initialize(base_url:, api_key:)
      @base_url = base_url
      @api_key = api_key
    end

    def build(endpoint, params = {})
      # Ensure proper URL joining
      base_url = @base_url.end_with?('/') ? @base_url : "#{@base_url}/"
      endpoint = endpoint.start_with?('/') ? endpoint[1..-1] : endpoint
      uri = URI.parse("#{base_url}#{endpoint}")
      
      params = params.merge(appid: @api_key) if @api_key
      uri.query = URI.encode_www_form(params) if params.any?
      
      uri
    end
  end
end