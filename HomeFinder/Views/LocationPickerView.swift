import SwiftUI
import SwiftData

struct LocationPickerView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \StorageLocation.name) private var locations: [StorageLocation]

    @Binding var selection: StorageLocation?

    @State private var newName = ""
    @State private var newArea = ""
    @State private var aiBreakdown: LocationBreakdown?
    @State private var isRefining = false

    var body: some View {
        NavigationStack {
            List {
                Section("Create new place") {
                    TextField("Place name (e.g. Top drawer)", text: $newName)
                    DictationButton(text: $newName, idlePrompt: "Speak the location")

                    if let suggestion = currentSuggestion {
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

                    if LocationIntelligence.shared.isOnDeviceModelAvailable,
                       !newName.trimmingCharacters(in: .whitespaces).isEmpty {
                        Button {
                            Task { await refineWithOnDeviceModel() }
                        } label: {
                            HStack(spacing: 6) {
                                if isRefining {
                                    ProgressView()
                                } else {
                                    Image(systemName: "sparkles")
                                }
                                Text("Refine with on-device AI")
                            }
                            .font(.caption)
                        }
                        .disabled(isRefining)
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
            .onChange(of: newName) { _, _ in aiBreakdown = nil }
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
    /// and the user hasn't already filled in the area field. Prefers an
    /// on-device AI refinement when one is available, else instant rules.
    private var currentSuggestion: LocationBreakdown? {
        guard newArea.trimmingCharacters(in: .whitespaces).isEmpty else { return nil }
        if let aiBreakdown, aiBreakdown.isUseful { return aiBreakdown }
        let quick = LocationIntelligence.shared.quickBreakdown(newName)
        return quick.isUseful ? quick : nil
    }

    private func applySplit(_ result: LocationBreakdown) {
        newArea = result.area
        newName = result.detail
        aiBreakdown = nil
    }

    private func refineWithOnDeviceModel() async {
        isRefining = true
        defer { isRefining = false }
        let result = await LocationIntelligence.shared.smartBreakdown(newName)
        if result.isUseful {
            aiBreakdown = result
        }
    }

    private func deleteLocations(at offsets: IndexSet) {
        for index in offsets {
            let location = locations[index]
            if selection?.id == location.id { selection = nil }
            modelContext.delete(location)
        }
    }
}
