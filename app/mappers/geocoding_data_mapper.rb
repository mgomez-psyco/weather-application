module Geocoding
  class GeocodingDataMapper
    def self.map_geocoding_result(data, cache_key = nil)
      lat = data['lat']
      lon = data['lon']
      city = data['name'] || ''
      state = data['state'] || ''
      country = data['country'] || ''

      result_data = { lat: lat, lon: lon, city: city, state: state, country: country }
      
      [cache_key || generate_cache_key(city, state, country, lat, lon), result_data]
    end

    private

    def self.generate_cache_key(city, state, country, lat, lon)
      city    = normalize(city)
      state   = normalize(state)
      country = normalize(country)

      if city && state && country
        "#{city}_#{state}_#{country}"
      elsif city && country
        "#{city}_#{country}"
      elsif city && state
        "#{city}_#{state}"
      elsif state && country
        "#{state}_#{country}"
      elsif city
        city
      else
        "#{lat}_#{lon}"
      end
    end

    def self.normalize(str)
      return nil if str.blank?

      str.downcase.gsub(/\s+/, '_')
    end
  end
end