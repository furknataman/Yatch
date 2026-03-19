import Foundation
import CoreLocation
import WeatherKit
import Combine

/// Wraps Apple WeatherKit to provide marine-relevant weather data.
///
/// Requires the **WeatherKit** capability and an active Apple Developer
/// Program membership with the WeatherKit entitlement.
final class HELMWeatherService: ObservableObject {

    // MARK: - Published State

    @Published var currentTemp: Double?            // Celsius
    @Published var conditionDescription: String?
    @Published var conditionSymbol: String?         // SF Symbol name
    @Published var windSpeedKnots: Double?
    @Published var windDirectionDegrees: Double?
    @Published var humidity: Double?                // 0–1
    @Published var visibility: Double?              // metres
    @Published var pressure: Double?                // hPa
    @Published var uvIndex: Int?
    @Published var waveHeight: Double?              // metres (placeholder — see note)

    @Published var isLoading: Bool = false
    @Published var lastUpdated: Date?
    @Published var errorMessage: String?

    // MARK: - Private

    private let weatherService = WeatherKit.WeatherService.shared

    // MARK: - Public API

    /// Fetches current weather for the given location.
    ///
    /// - Parameter location: The `CLLocation` to query.
    @MainActor
    func fetchWeather(for location: CLLocation) async {
        isLoading = true
        errorMessage = nil

        do {
            let weather = try await weatherService.weather(for: location)
            let current = weather.currentWeather

            currentTemp = current.temperature.value                                 // Celsius by default
            conditionDescription = current.condition.description
            conditionSymbol = current.symbolName

            // WeatherKit reports wind speed in km/h; convert to knots.
            let windKmH = current.wind.speed.value
            windSpeedKnots = windKmH * 0.539957

            windDirectionDegrees = current.wind.direction.value
            humidity = current.humidity
            visibility = current.visibility.value                                    // metres
            pressure = current.pressure.value                                        // hPa
            uvIndex = current.uvIndex.value

            // NOTE: Apple WeatherKit does not currently expose wave height.
            // For a production app you would integrate a marine weather API
            // (e.g. NOAA NDBC, Stormglass, or Open-Meteo Marine) here.
            // We leave `waveHeight` as nil until that integration is added.

            lastUpdated = Date.now
        } catch {
            errorMessage = error.localizedDescription
            #if DEBUG
            print("[HELMWeatherService] Error: \(error)")
            #endif
        }

        isLoading = false
    }

    /// Beaufort scale description from wind speed in knots.
    var beaufortDescription: String? {
        guard let knots = windSpeedKnots else { return nil }
        switch knots {
        case ..<1:    return "Calm"
        case 1..<4:   return "Light Air"
        case 4..<7:   return "Light Breeze"
        case 7..<11:  return "Gentle Breeze"
        case 11..<17: return "Moderate Breeze"
        case 17..<22: return "Fresh Breeze"
        case 22..<28: return "Strong Breeze"
        case 28..<34: return "Near Gale"
        case 34..<41: return "Gale"
        case 41..<48: return "Strong Gale"
        case 48..<56: return "Storm"
        case 56..<64: return "Violent Storm"
        default:      return "Hurricane Force"
        }
    }

    /// Cardinal wind direction (e.g. "NNW") from degrees.
    var windCardinal: String? {
        guard let deg = windDirectionDegrees else { return nil }
        let directions = ["N","NNE","NE","ENE","E","ESE","SE","SSE",
                          "S","SSW","SW","WSW","W","WNW","NW","NNW"]
        let index = Int((deg + 11.25) / 22.5) % 16
        return directions[index]
    }

    /// Temperature formatted in the user's preferred unit.
    func formattedTemperature(useFahrenheit: Bool = false) -> String? {
        guard let temp = currentTemp else { return nil }
        if useFahrenheit {
            return String(format: "%.0f\u{00B0}F", temp * 9.0 / 5.0 + 32)
        }
        return String(format: "%.0f\u{00B0}C", temp)
    }
}
