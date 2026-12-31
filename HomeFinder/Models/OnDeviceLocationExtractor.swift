import Foundation

#if canImport(FoundationModels)
import FoundationModels

/// Uses Apple's on-device language model (iOS 26+, Apple Intelligence) to split
/// a location phrase. Runs entirely on-device — no network, no API key, and no
/// regional restriction, so it behaves the same in China and the US.
@available(iOS 26.0, *)
struct OnDeviceLocationExtractor: LocationExtractor {

    /// Guided-generation schema: the model fills these fields directly.
    @Generable
    struct Breakdown {
        @Guide(description: "The room or zone only, e.g. 南屋, 主卧室, garage, kitchen. Empty string if the phrase mentions no room.")
        var area: String

        @Guide(description: "The specific spot within the area, e.g. 书架第一层, top drawer, blue bin.")
        var detail: String
    }

    static var isAvailable: Bool {
        switch SystemLanguageModel.default.availability {
        case .available:
            return true
        default:
            return false
        }
    }

    private static let instructions = """
    You split a short home-storage location phrase into two parts:
    - area: the room or zone (e.g. 南屋, 主卧室, garage)
    - detail: the specific spot inside that area (e.g. 书架第一层, top drawer)
    Always keep the user's original language. If no room is mentioned, set area to an empty string and put everything in detail.
    """

    func extract(from text: String) async -> LocationBreakdown {
        (try? await run(text)) ?? LocationBreakdown(area: "", detail: text)
    }

    /// Like `extract`, but returns nil on failure so callers can fall back.
    func extractIfPossible(from text: String) async -> LocationBreakdown? {
        try? await run(text)
    }

    private func run(_ text: String) async throws -> LocationBreakdown {
        let session = LanguageModelSession(instructions: Self.instructions)
        let response = try await session.respond(
            to: "Phrase: \(text)",
            generating: Breakdown.self
        )
        return LocationBreakdown(
            area: response.content.area.trimmingCharacters(in: .whitespacesAndNewlines),
            detail: response.content.detail.trimmingCharacters(in: .whitespacesAndNewlines)
        )
    }
}
#endif
