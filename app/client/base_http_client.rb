require 'net/http'
require 'timeout'
require_relative 'url_builder'
require_relative 'retry_handler'

module Weather
  class GenericHttpClient
    attr_reader :read_timeout, :open_timeout

    def initialize(base_url:, api_key:, read_timeout: 5, open_timeout: 5)
      @url_builder = UrlBuilder.new(base_url: base_url, api_key: api_key)
      @read_timeout = read_timeout
      @open_timeout = open_timeout
    end

    def get(endpoint, params = {})
      uri = @url_builder.build(endpoint, params)

      response = RetryHandler.with_retry do
        make_http_request(uri) { |http| http.request(Net::HTTP::Get.new(uri)) }
      end

      # Raise if not successful
      raise Net::HTTPError.new(response.message, response) unless response.is_a?(Net::HTTPSuccess)

      JSON.parse(response.body)
    end

    private

    def make_http_request(uri)
      Net::HTTP.start(
        uri.host, 
        uri.port,
        use_ssl: uri.scheme == "https",
        read_timeout: @read_timeout,
        open_timeout: @open_timeout
      ) do |http|
        yield(http)
      end
    end
  end
end
