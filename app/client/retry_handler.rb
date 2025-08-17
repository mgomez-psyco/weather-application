module Weather
  class RetryHandler
    MAX_RETRIES = 3
    RETRY_DELAY = 2 # seconds

    def self.with_retry(max_retries: MAX_RETRIES, delay: RETRY_DELAY)
      retries = 0
      begin
        yield
      rescue Net::OpenTimeout, Net::ReadTimeout, Timeout::Error => e
        retries += 1
        if retries <= max_retries
          Rails.logger.warn "Request failed (attempt #{retries}/#{max_retries}): #{e.message}. Retrying in #{delay}s..."
          sleep(delay)
          retry
        else
          Rails.logger.error "Request failed after #{max_retries} retries: #{e.message}"
          raise e
        end
      end
    end
  end
end