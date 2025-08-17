# Weather Forecast Application

A production-quality Ruby on Rails application that provides current weather conditions and forecasts for any location worldwide. Built with **SOLID principles**, comprehensive error handling, and modern architectural patterns.

## 🌟 Features

- **Global Weather Data**: Get weather information using city, state, country combinations or US ZIP codes (5 digits only)
- **Weather Icons**: Visual weather icons (emoji format) with descriptive hover tooltips for both current weather and forecasts
- **Current Conditions**: Temperature, humidity, pressure, wind speed/direction, visibility, cloud cover, and sunrise/sunset times
- **5-Day Forecast**: Extended weather predictions with daily high/low temperatures and weather icons
- **Location Details**: Displays complete location information including city, state, country, and coordinates
- **Intelligent Caching**: 30-minute cache per location with automatic retry logic
- **Raw Temperature Display**: Shows exact temperatures as received from the weather API without conversion
- **Responsive Design**: Mobile-first design that works on all devices
- **RESTful API**: JSON API endpoints for programmatic access
- **Enhanced Error Handling**: Comprehensive HTTP error handling with user-friendly messages
- **Performance Optimized**: Retry mechanisms, timeout handling, and efficient data mapping

## 🏗️ Architecture & SOLID Principles

This application demonstrates enterprise-level software engineering practices with **SOLID principles** throughout:

### SOLID Implementation

1. **Single Responsibility Principle**
   - Each class has one reason to change
   - `WeatherDataMapper` only handles data transformation
   - `ForecastProcessor` only handles forecast data processing
   - `GeocodingDataMapper` only handles geocoding data transformation
   - HTTP clients only handle API communication

2. **Open/Closed Principle**
   - Easy to extend with new converters/formatters
   - New error handlers can be added without modifying existing ones
   - Service interfaces allow new implementations

3. **Liskov Substitution Principle**
   - HTTP clients are interchangeable
   - Services depend on abstractions, not implementations

4. **Interface Segregation Principle**
   - Clients don't depend on interfaces they don't use
   - Focused service interfaces for specific responsibilities

5. **Dependency Inversion Principle**
   - High-level modules don't depend on low-level modules
   - All dependencies are injected through constructors

### Architecture Overview

```
Application Structure
├── Controllers
│   └── WeatherController (HTTP interface)
├── Services
│   ├── Weather::WeatherService (Main orchestrator)
│   ├── Weather::WeatherDataService (API coordination)
│   ├── Weather::CurrentWeatherService
│   ├── Weather::DailyForecastService
│   ├── Weather::HourlyForecastService
│   ├── Geocoding::GeocodingService (Location routing)
│   ├── Geocoding::ZipGeocoder (US ZIP codes only)
│   ├── Geocoding::DirectGeocoder (Global locations)
│   └── Caching::WeatherCacheService
├── HTTP Clients (with SOLID error handling)
│   ├── Weather::GenericHttpClient
│   ├── Weather::HttpClient
│   ├── Geocoding::HttpClient
│   ├── ResponseHandler
│   ├── UrlBuilder
│   └── RetryHandler
├── Data Processing (Single Responsibility)
│   ├── WeatherDataMapper (includes icon extraction)
│   ├── GeocodingDataMapper (includes state information)
│   └── ForecastProcessor (groups forecasts and extracts icons)
├── UI Helpers
│   └── ApplicationHelper (weather icon formatting)
├── Error Handling
│   └── ApplicationController (comprehensive HTTP error handling)
└── Presenters
    └── WeatherPresenter (includes icon and state data)
```

### Key Design Patterns

- **Builder Pattern**: `WeatherServiceBuilder` manages dependency injection
- **Strategy Pattern**: Different geocoding strategies (US ZIP vs global direct geocoding)
- **Facade Pattern**: Simplified interfaces to complex subsystems
- **Repository Pattern**: Clean data access abstraction
- **Decorator Pattern**: Enhanced error handling with context

## 🚀 Quick Start

### Prerequisites

- Ruby 3.3.9+
- Rails 8.0.2+
- OpenWeatherMap API key (free at [openweathermap.org](https://openweathermap.org/api))

*Note: No database required - this is a stateless API-driven application*

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/your-username/weather-app.git
   cd weather-app
   ```

2. **Install dependencies**
   ```bash
   bundle install
   ```

3. **Configure API key**
   
   **Option 1: Environment variable (recommended)**
   ```powershell
   # PowerShell (Windows)
   $env:OPENWEATHERMAP_API_KEY = "your_api_key_here"
   
   # Bash (Linux/Mac)
   export OPENWEATHERMAP_API_KEY="your_api_key_here"
   ```
   
   **Option 2: .env file**
   ```bash
   echo "OPENWEATHERMAP_API_KEY=your_api_key_here" > .env
   ```

4. **Start the server**
   ```bash
   rails server
   ```

5. **Visit the application**
   Open [http://localhost:3000](http://localhost:3000) in your browser

## 🧪 Testing

Comprehensive test coverage following best practices:

### Running Tests

```bash
# Run all tests
bundle exec rspec

# Run with coverage report
bundle exec rspec --format documentation

# Run specific test categories
bundle exec rspec spec/controllers/
bundle exec rspec spec/services/
bundle exec rspec spec/mappers/
bundle exec rspec spec/handlers/

# Run tests with verbose output
bundle exec rspec --format documentation --color
```

### Test Architecture

- **Controller Tests**: HTTP request/response handling with proper mocking
- **Service Tests**: Business logic and caching behavior
- **Unit Tests**: Individual component testing (mappers, converters, handlers)
- **Integration Tests**: Cross-service functionality
- **Error Handling Tests**: Comprehensive error scenario coverage

### Test Categories

```
spec/
├── controllers/
│   └── weather_controller_spec.rb
├── services/
│   ├── weather/weather_service_spec.rb
│   └── geocoding/geocoding_service_spec.rb
├── mappers/
│   └── weather_data_mapper_spec.rb
├── handlers/
│   └── weather_error_handler_spec.rb
└── support/
    ├── weather_mocks.rb
    └── geocoding_mocks.rb
```

## 🌍 Location Input Formats

The application supports multiple location input formats with different geocoding strategies:

### Supported Formats

| Format | Example | Geocoding Method | Notes |
|--------|---------|------------------|-------|
| **US ZIP Code** | `10001`, `90210` | ZIP Geocoder | 5 digits only, USA only |
| **City Name** | `London`, `Paris` | Direct Geocoder | Global support |
| **City, Country** | `London, UK`, `Paris, France` | Direct Geocoder | Recommended for accuracy |
| **City, State** | `New York, NY`, `Austin, TX` | Direct Geocoder | US cities |
| **City, State, Country** | `Sydney, NSW, AU`, `Paris, France` | Direct Geocoder | Most precise |

### Geocoding System Architecture

The application uses two separate geocoding strategies:

1. **ZipGeocoder** (US ZIP codes only)
   - Handles exactly 5-digit numeric inputs
   - Routes to OpenWeatherMap ZIP geocoding API
   - Only works for United States ZIP codes

2. **DirectGeocoder** (Everything else)
   - Handles city names, city/state/country combinations
   - Routes to OpenWeatherMap direct geocoding API  
   - Does NOT support zip/postal codes of any country

### Important Notes

- **ZIP Code Limitation**: Only 5-digit US ZIP codes are supported for direct ZIP lookup
- **International Postal Codes**: NOT supported as standalone searches - use city name instead (e.g., "London" not "SW1A 1AA")
- **Direct Geocoder**: Handles city names, addresses, but NOT zip/postal codes
- **Accuracy**: Include country/state codes for better geocoding accuracy
- **Case Insensitive**: All searches are case-insensitive

## 📚 API Documentation

### Web Interface

- `GET /` - Main weather search interface
- `POST /forecasts` - Weather search results with temperature unit selection
- `DELETE /forecasts/cache` - Clear weather cache
- `GET /weather/search` - JSON API endpoint

### JSON API

#### Get Weather Data
```http
GET /weather/search?query=London&unit=celsius
```

#### Parameters
- `query` (required): City name, address, or US ZIP code (5 digits only)
- `unit` (optional): `celsius` or `fahrenheit` (default: celsius)

**Note**: Only 5-digit US ZIP codes are supported. International postal codes are NOT supported - use city name instead (e.g., "London" not "SW1A 1AA").

#### Response Format
```json
{
  "current": {
    "temperature": 15.0,
    "temp_min": 12.0,
    "temp_max": 18.0,
    "feels_like": 14.0,
    "humidity": 65,
    "pressure": 1013,
    "description": "partly cloudy",
    "weather_main": "Clouds",
    "icon": "02d",
    "wind_speed": 3.5,
    "wind_direction": 180,
    "location": "London, GB",
    "sunrise": 1642147200,
    "sunset": 1642176000
  },
  "forecast": [
    {
      "date": "2024-01-15",
      "temp_min": 10.0,
      "temp_max": 16.0,
      "description": "light rain",
      "icon": "10d"
    }
  ],
  "next_hours": [
    {
      "time": "2024-01-15 15:00:00",
      "temperature": 16.0,
      "description": "cloudy",
      "icon": "04d"
    }
  ],
  "cached": false,
  "coordinates": {
    "lat": 51.5074,
    "lon": -0.1278,
    "city": "London",
    "state": "",
    "country": "GB"
  }
}
```

## ⚙️ Configuration

### Environment Variables

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `OPENWEATHERMAP_API_KEY` | OpenWeatherMap API key | - | Yes |

### Performance Configuration

- **Weather Cache TTL**: 30 minutes per location
- **HTTP Timeouts**: 30s read, 15s connection
- **Retry Logic**: 3 attempts with 2s delays
- **Temperature Display**: Raw API values without conversion (efficient caching)

### Error Handling

- **Network timeouts**: Automatic retry with exponential backoff
- **API errors**: Mapped to user-friendly messages
- **Invalid locations**: Graceful error handling with specific "Location not found" messages
- **HTTP 404 errors**: Detected by message content and response codes
- **Service unavailable**: Proper HTTP status codes

## 🔧 Development

### Code Quality

- **SOLID Principles**: Implemented throughout the codebase
- **Single Responsibility**: Each class has one clear purpose
- **Dependency Injection**: All services use constructor injection
- **Error Handling**: Comprehensive error mapping and logging
- **Testing**: Unit and integration tests with proper mocking

### Key Components

#### HTTP Layer
- `GenericHttpClient`: Base HTTP functionality
- `ResponseHandler`: Unified HTTP response and network error handling
- `RetryHandler`: Automatic retry logic
- `UrlBuilder`: URL construction and parameter handling

#### Data Processing
- `WeatherDataMapper`: API response transformation
- `GeocodingDataMapper`: Geocoding response processing
- `ForecastProcessor`: Forecast data grouping and filtering

#### UI Helpers
- `ApplicationHelper`: Weather icon emoji formatting and tooltips
- `WindFormatter`: Wind display formatting

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Write tests for your changes
4. Ensure all tests pass (`bundle exec rspec`)
5. Commit your changes (`git commit -m 'feat: add amazing feature'`)
6. Push to the branch (`git push origin feature/amazing-feature`)
7. Open a Pull Request

## 📄 License

This project is licensed under the MIT License.

## 🙏 Acknowledgments

- [OpenWeatherMap](https://openweathermap.org/) for providing weather data API
- [Ruby on Rails](https://rubyonrails.org/) for the excellent web framework
- [RSpec](https://rspec.info/) for the testing framework

---

Built with ❤️ using Ruby on Rails, SOLID principles, and modern software engineering practices.