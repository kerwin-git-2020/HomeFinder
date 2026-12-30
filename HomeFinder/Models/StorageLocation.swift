import Foundation
import SwiftData

/// A place where items are stored, e.g. "Bedroom closet, top drawer".
@Model
final class StorageLocation {
    var id: UUID = UUID()
    var name: String = ""
    /// Optional broader area, e.g. "Bedroom", used for grouping.
    var area: String = ""
    var createdAt: Date = Date()

    @Relationship(deleteRule: .nullify)
    var items: [Item]? = []

    init(name: String = "", area: String = "") {
        self.id = UUID()
        self.name = name
        self.area = area
        self.createdAt = Date()
    }
}

extension StorageLocation {
    var itemCount: Int { items?.count ?? 0 }

    var displayTitle: String {
        if area.isEmpty { return name }
        return "\(area) · \(name)"
    }
}
