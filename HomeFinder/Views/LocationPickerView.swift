import SwiftUI
import SwiftData

struct LocationPickerView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \StorageLocation.name) private var locations: [StorageLocation]

    @Binding var selection: StorageLocation?

    @State private var newName = ""
    @State private var newArea = ""

    var body: some View {
        NavigationStack {
            List {
                Section("Create new place") {
                    TextField("Place name (e.g. Top drawer)", text: $newName)
                    DictationButton(text: $newName, idlePrompt: "Speak the location")

                    if let suggestion = splitSuggestion {
                        Button {
                            applySplit(suggestion)
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "wand.and.stars")
                                Text("Split into ")
                                    + Text(suggestion.area).bold()
                                    + Text(" + ")
                                    + Text(suggestion.detail).bold()
                            }
                            .font(.caption)
                        }
                    }

                    TextField("Area (optional, e.g. Bedroom)", text: $newArea)
                    Button("Add place") { addLocation() }
                        .disabled(newName.trimmingCharacters(in: .whitespaces).isEmpty)
                }

                if !locations.isEmpty {
                    Section("Existing places") {
                        ForEach(locations) { location in
                            Button {
                                selection = location
                                dismiss()
                            } label: {
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text(location.name)
                                        if !location.area.isEmpty {
                                            Text(location.area)
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                    Spacer()
                                    if selection?.id == location.id {
                                        Image(systemName: "checkmark")
                                            .foregroundStyle(.tint)
                                    }
                                }
                            }
                            .foregroundStyle(.primary)
                        }
                        .onDelete(perform: deleteLocations)
                    }
                }
            }
            .navigationTitle("Choose Place")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
                if selection != nil {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Clear") {
                            selection = nil
                            dismiss()
                        }
                    }
                }
            }
        }
    }

    private func addLocation() {
        var name = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        var area = newArea.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }

        // Auto-split "南屋书架第一层" -> area "南屋" + place "书架第一层"
        // only when the user hasn't set an area themselves.
        if area.isEmpty {
            let parsed = LocationParser.parse(name)
            if !parsed.area.isEmpty && !parsed.detail.isEmpty {
                area = parsed.area
                name = parsed.detail
            }
        }

        let location = StorageLocation(name: name, area: area)
        modelContext.insert(location)
        selection = location
        dismiss()
    }

    /// A non-destructive suggestion shown only when an area can be detected
    /// and the user hasn't already filled in the area field.
    private var splitSuggestion: LocationParser.Result? {
        guard newArea.trimmingCharacters(in: .whitespaces).isEmpty else { return nil }
        let parsed = LocationParser.parse(newName)
        guard !parsed.area.isEmpty, !parsed.detail.isEmpty else { return nil }
        return parsed
    }

    private func applySplit(_ result: LocationParser.Result) {
        newArea = result.area
        newName = result.detail
    }

    private func deleteLocations(at offsets: IndexSet) {
        for index in offsets {
            let location = locations[index]
            if selection?.id == location.id { selection = nil }
            modelContext.delete(location)
        }
    }
}
