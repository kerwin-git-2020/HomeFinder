import SwiftUI
import SwiftData

struct LocationsListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \StorageLocation.name) private var locations: [StorageLocation]

    var body: some View {
        NavigationStack {
            Group {
                if locations.isEmpty {
                    ContentUnavailableView(
                        "No Places Yet",
                        systemImage: "square.grid.2x2",
                        description: Text("Places you assign to items will show up here.")
                    )
                } else {
                    List {
                        ForEach(locations) { location in
                            NavigationLink {
                                LocationDetailView(location: location)
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(location.name)
                                            .font(.headline)
                                        if !location.area.isEmpty {
                                            Text(location.area)
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                    Spacer()
                                    Text("\(location.itemCount)")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .onDelete(perform: deleteLocations)
                    }
                }
            }
            .navigationTitle("Places")
        }
    }

    private func deleteLocations(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(locations[index])
        }
    }
}

struct LocationDetailView: View {
    let location: StorageLocation

    private var items: [Item] {
        (location.items ?? []).sorted { $0.updatedAt > $1.updatedAt }
    }

    var body: some View {
        Group {
            if items.isEmpty {
                ContentUnavailableView(
                    "No Items Here",
                    systemImage: "shippingbox",
                    description: Text("Assign this place to an item to see it listed here.")
                )
            } else {
                List {
                    ForEach(items) { item in
                        NavigationLink {
                            ItemDetailView(item: item)
                        } label: {
                            ItemRow(item: item)
                        }
                    }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle(location.displayTitle)
        .navigationBarTitleDisplayMode(.inline)
    }
}
