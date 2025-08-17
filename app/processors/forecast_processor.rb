module Weather
  class ForecastProcessor
    def self.group_by_day(data, timezone_offset)
      data['list'].group_by do |item|
        (Time.parse(item['dt_txt']).utc + timezone_offset).to_date
      end
    end

    def self.map_daily_forecasts(grouped_data)
      grouped_data
        .sort_by { |date, _| date }
        .map do |date, entries|
          temps_min = entries.map { |e| e.dig('main', 'temp_min') }
          temps_max = entries.map { |e| e.dig('main', 'temp_max') }
          descriptions = entries.map { |e| e.dig('weather', 0, 'description') }
          icons = entries.map { |e| e.dig('weather', 0, 'icon') }

          {
            date: date,
            temp_min: temps_min.min,
            temp_max: temps_max.max,
            description: descriptions.first,
            icon: icons.compact.first
          }
        end
    end
  end
end