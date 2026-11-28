import CoreLocation
import FeltThatCore

enum ZipCodeGeocoder {
    struct Result: Sendable {
        let coordinate: Coordinate
        let normalizedZIP: String
        let placeSummary: String
    }

    enum GeocodeError: LocalizedError {
        case invalidFormat
        case notFound
        case failed(String)

        var errorDescription: String? {
            switch self {
            case .invalidFormat:
                return "Enter a valid US ZIP (5 digits, or 5+4)."
            case .notFound:
                return "We couldn’t find that ZIP code."
            case .failed(let message):
                return message
            }
        }
    }

    /// Normalizes user input to `#####` or `#####-####`.
    static func normalize(_ raw: String) -> String? {
        let digits = raw.filter(\.isNumber)
        switch digits.count {
        case 5:
            return String(digits)
        case 9:
            return "\(digits.prefix(5))-\(digits.suffix(4))"
        default:
            return nil
        }
    }

    @MainActor
    static func lookup(_ raw: String) async throws -> Result {
        guard let normalized = normalize(raw) else {
            throw GeocodeError.invalidFormat
        }

        let geocoder = CLGeocoder()
        let query = "\(normalized), United States"
        let placemarks: [CLPlacemark]
        do {
            placemarks = try await geocoder.geocodeAddressString(query)
        } catch {
            throw GeocodeError.failed(error.localizedDescription)
        }

        guard let placemark = placemarks.first, let location = placemark.location else {
            throw GeocodeError.notFound
        }

        let summary = [placemark.locality, placemark.administrativeArea]
            .compactMap { $0 }
            .joined(separator: ", ")
        let placeSummary = summary.isEmpty ? "ZIP \(normalized)" : "\(summary) (\(normalized))"

        return Result(
            coordinate: Coordinate(
                latitude: location.coordinate.latitude,
                longitude: location.coordinate.longitude
            ),
            normalizedZIP: normalized,
            placeSummary: placeSummary
        )
    }
}