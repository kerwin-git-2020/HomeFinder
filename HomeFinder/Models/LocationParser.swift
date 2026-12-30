import Foundation

/// Splits a free-form location phrase into an *area* (room / zone) and the
/// remaining *detail*, using local keyword rules only — no AI, no network.
///
/// Examples:
///   "南屋书架第一层"   -> area: "南屋",   detail: "书架第一层"
///   "主卧室顶层抽屉"   -> area: "主卧室", detail: "顶层抽屉"
///   "garage blue bin" -> area: "garage", detail: "blue bin"
///   "书架第一层"       -> area: "",       detail: "书架第一层"
enum LocationParser {

    struct Result: Equatable {
        var area: String
        var detail: String
    }

    /// Curated room / zone words. Longer, more specific words come first so
    /// "主卧室" is preferred over "主卧" / "卧室".
    private static let areaKeywords: [String] = [
        // Chinese rooms & zones
        "主卧室", "次卧室", "主卧", "次卧", "卧室", "客厅", "餐厅", "书房",
        "厨房", "卫生间", "洗手间", "浴室", "阳台", "储藏室", "储物间",
        "衣帽间", "玄关", "车库", "地下室", "阁楼", "杂物间", "工作间",
        "南屋", "北屋", "东屋", "西屋", "正房", "偏房", "楼上", "楼下",
        "院子", "车棚", "仓库",
        // English rooms & zones
        "living room", "dining room", "bedroom", "bathroom", "kitchen",
        "garage", "basement", "attic", "closet", "pantry", "study",
        "balcony", "hallway", "office", "south room", "north room",
        "east room", "west room"
    ].sorted { $0.count > $1.count }

    /// Generic Chinese "room" suffix pattern, anchored at the start:
    /// up to 3 chars followed by 室/房/屋/间/厅, e.g. "三号房", "放杂物的屋".
    private static let genericAreaRegex = try? NSRegularExpression(
        pattern: "^[\\u4e00-\\u9fa5A-Za-z0-9]{1,3}(室|房|屋|间|厅)"
    )

    static func parse(_ raw: String) -> Result {
        let text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return Result(area: "", detail: "") }

        // 1. Curated keyword match (case-insensitive) on the original string.
        for keyword in areaKeywords {
            guard let range = text.range(of: keyword, options: .caseInsensitive) else { continue }
            let area = String(text[range])
            var detail = text
            detail.removeSubrange(range)
            return Result(area: area, detail: cleanup(detail))
        }

        // 2. Generic "…室/房/屋/间/厅" prefix.
        if let regex = genericAreaRegex {
            let full = NSRange(text.startIndex..., in: text)
            if let match = regex.firstMatch(in: text, range: full),
               let matchRange = Range(match.range, in: text) {
                let area = String(text[matchRange])
                let detail = String(text[matchRange.upperBound...])
                return Result(area: area, detail: cleanup(detail))
            }
        }

        // 3. No area detected — keep everything as detail.
        return Result(area: "", detail: text)
    }

    /// Trim leftover separators/spaces that can remain after removing the area.
    private static func cleanup(_ value: String) -> String {
        let separators = CharacterSet(charactersIn: " ,，、。.:：;；-—_")
            .union(.whitespacesAndNewlines)
        return value.trimmingCharacters(in: separators)
    }
}
