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
        let name = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        let location = StorageLocation(name: name, area: newArea.trimmingCharacters(in: .whitespacesAndNewlines))
        modelContext.insert(location)
        selection = location
        dismiss()
    }

    private func deleteLocations(at offsets: IndexSet) {
        for index in offsets {
            let location = locations[index]
            if selection?.id == location.id { selection = nil }
            modelContext.delete(location)
        }
    }
}
