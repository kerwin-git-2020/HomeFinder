import Foundation
import SwiftData

/// In-memory sample data so SwiftUI previews render with content.
enum PreviewData {
    @MainActor
    static let container: ModelContainer = {
        let schema = Schema([Item.self, StorageLocation.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let container = try! ModelContainer(for: schema, configurations: [configuration])
        let context = container.mainContext

        let closet = StorageLocation(name: "Top drawer", area: "Bedroom")
        let garage = StorageLocation(name: "Blue bin", area: "Garage")
        context.insert(closet)
        context.insert(garage)

        let passport = Item(name: "Passport", notes: "In the red folder", tags: ["documents"], location: closet)
        let charger = Item(name: "Laptop charger", tags: ["electronics"], location: garage)
        let gift = Item(name: "Birthday gift", notes: "For mom, hide until March", tags: ["gift"], location: closet)
        context.insert(passport)
        context.insert(charger)
        context.insert(gift)

        return container
    }()
}
