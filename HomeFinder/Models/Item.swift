import Foundation
import SwiftData

@Model
final class Item {
    var id: UUID = UUID()
    var name: String = ""
    var notes: String = ""
    /// Comma-free tags stored as an array, e.g. ["winter", "documents"].
    var tags: [String] = []
    /// JPEG photo data captured from camera or picked from library.
    @Attribute(.externalStorage) var photoData: Data?
    var createdAt: Date = Date()
    var updatedAt: Date = Date()

    @Relationship(deleteRule: .nullify, inverse: \StorageLocation.items)
    var location: StorageLocation?

    init(
        name: String = "",
        notes: String = "",
        tags: [String] = [],
        photoData: Data? = nil,
        location: StorageLocation? = nil
    ) {
        self.id = UUID()
        self.name = name
        self.notes = notes
        self.tags = tags
        self.photoData = photoData
        self.location = location
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

extension Item {
    var tagsDisplay: String {
        tags.joined(separator: ", ")
    }

    func matches(_ query: String) -> Bool {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return true }
        if name.lowercased().contains(q) { return true }
        if notes.lowercased().contains(q) { return true }
        if (location?.name.lowercased().contains(q) ?? false) { return true }
        if tags.contains(where: { $0.lowercased().contains(q) }) { return true }
        return false
    }
}
