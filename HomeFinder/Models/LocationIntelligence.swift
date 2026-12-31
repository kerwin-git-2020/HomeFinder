import Foundation

/// The structured result of interpreting a location phrase.
struct LocationBreakdown: Equatable {
    var area: String
    var detail: String

    var isUseful: Bool {
        !area.isEmpty && !detail.isEmpty
    }
}

/// Anything that can turn a free-form phrase into a `LocationBreakdown`.
/// Implementations: on-device rules (all phones) and Apple's on-device
/// language model (iOS 26+). The protocol lets us add a cloud backend later
/// without touching the UI.
protocol LocationExtractor {
    func extract(from text: String) async -> LocationBreakdown
}

/// Fast, offline, works on every device. Wraps the keyword `LocationParser`.
struct RuleBasedLocationExtractor: LocationExtractor {
    func extract(from text: String) async -> LocationBreakdown {
        let parsed = LocationParser.parse(text)
        return LocationBreakdown(area: parsed.area, detail: parsed.detail)
    }
}

/// Picks the best available extractor and exposes it to the UI.
///
/// - `quickBreakdown` is synchronous rule-based parsing for instant feedback.
/// - `smartBreakdown` upgrades to the on-device language model when the device
///   supports it (iOS 26+, Apple Intelligence), otherwise falls back to rules.
///   Both paths run fully on-device, so this works identically in China and the US.
@MainActor
final class LocationIntelligence {
    static let shared = LocationIntelligence()

    private init() {}

    /// Whether the Apple on-device language model can be used right now.
    var isOnDeviceModelAvailable: Bool {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            return OnDeviceLocationExtractor.isAvailable
        }
        #endif
        return false
    }

    /// Instant, rule-based parsing. Safe to call on every keystroke.
    func quickBreakdown(_ text: String) -> LocationBreakdown {
        let parsed = LocationParser.parse(text)
        return LocationBreakdown(area: parsed.area, detail: parsed.detail)
    }

    /// Best-effort parsing: on-device model if available, else rules.
    func smartBreakdown(_ text: String) async -> LocationBreakdown {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *), OnDeviceLocationExtractor.isAvailable {
            if let result = await OnDeviceLocationExtractor().extractIfPossible(from: text) {
                return result
            }
        }
        #endif
        return quickBreakdown(text)
    }
}
