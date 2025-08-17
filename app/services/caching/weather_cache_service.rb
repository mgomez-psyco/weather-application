module Caching
  class WeatherCacheService
    CACHE_EXPIRY = 30 * 60 # 30 minutes in seconds

    def initialize(cache_store = Rails.cache)
      @cache_store = cache_store
    end

    def get(cache_key)
      @cache_store.read(cache_key)
    end

    def set(cache_key, data)
      @cache_store.write(cache_key, data, expires_in: CACHE_EXPIRY)
    end

    def clear_all
      @cache_store.clear
    end

    def cached?(cache_key)
      @cache_store.exist?(cache_key)
    end
  end
end