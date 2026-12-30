import SwiftUI
import SwiftData
import PhotosUI

struct ItemEditView: View {
    enum Mode {
        case create
        case edit(Item)
    }

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let mode: Mode

    @State private var name = ""
    @State private var notes = ""
    @State private var tagText = ""
    @State private var photoData: Data?
    @State private var selectedLocation: StorageLocation?

    @State private var photosPickerItem: PhotosPickerItem?
    @State private var showingCamera = false
    @State private var showingLocationPicker = false

    private var isEditing: Bool {
        if case .edit = mode { return true }
        return false
    }

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Photo") {
                    photoSection
                }

                Section("Details") {
                    TextField("Item name", text: $name)
                    TextField("Tags (comma separated)", text: $tagText)
                        .autocorrectionDisabled()
                }

                Section("Where is it?") {
                    Button {
                        showingLocationPicker = true
                    } label: {
                        HStack {
                            Label("Place", systemImage: "mappin.and.ellipse")
                            Spacer()
                            Text(selectedLocation?.displayTitle ?? "Choose")
                                .foregroundStyle(selectedLocation == nil ? .secondary : .primary)
                        }
                    }
                }

                Section("Notes") {
                    TextField("Optional notes", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                    DictationButton(text: $notes, idlePrompt: "Tap to dictate")
                }
            }
            .navigationTitle(isEditing ? "Edit Item" : "New Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(!canSave)
                }
            }
            .sheet(isPresented: $showingCamera) {
                CameraPicker { image in
                    photoData = image.compressedJPEGData()
                }
                .ignoresSafeArea()
            }
            .sheet(isPresented: $showingLocationPicker) {
                LocationPickerView(selection: $selectedLocation)
            }
            .onChange(of: photosPickerItem) { _, newValue in
                guard let newValue else { return }
                Task {
                    if let data = try? await newValue.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        photoData = image.compressedJPEGData()
                    }
                }
            }
            .onAppear(perform: loadIfEditing)
        }
    }

    @ViewBuilder
    private var photoSection: some View {
        VStack(spacing: 12) {
            if let photoData, let uiImage = UIImage(data: photoData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 220)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            } else {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color(.secondarySystemBackground))
                    .frame(height: 160)
                    .overlay {
                        VStack(spacing: 8) {
                            Image(systemName: "camera")
                                .font(.largeTitle)
                            Text("Add a photo")
                                .font(.subheadline)
                        }
                        .foregroundStyle(.secondary)
                    }
            }

            HStack {
                if UIImagePickerController.isSourceTypeAvailable(.camera) {
                    Button {
                        showingCamera = true
                    } label: {
                        Label("Camera", systemImage: "camera")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                }

                PhotosPicker(selection: $photosPickerItem, matching: .images) {
                    Label("Library", systemImage: "photo.on.rectangle")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)

                if photoData != nil {
                    Button(role: .destructive) {
                        photoData = nil
                        photosPickerItem = nil
                    } label: {
                        Image(systemName: "trash")
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
    }

    private func loadIfEditing() {
        guard case .edit(let item) = mode else { return }
        // Populate once.
        guard name.isEmpty && photoData == nil && selectedLocation == nil else { return }
        name = item.name
        notes = item.notes
        tagText = item.tags.joined(separator: ", ")
        photoData = item.photoData
        selectedLocation = item.location
    }

    private func parsedTags() -> [String] {
        tagText
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    private func save() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        switch mode {
        case .create:
            let item = Item(
                name: trimmedName,
                notes: notes,
                tags: parsedTags(),
                photoData: photoData,
                location: selectedLocation
            )
            modelContext.insert(item)
        case .edit(let item):
            item.name = trimmedName
            item.notes = notes
            item.tags = parsedTags()
            item.photoData = photoData
            item.location = selectedLocation
            item.updatedAt = Date()
        }
        dismiss()
    }
}

#Preview {
    ItemEditView(mode: .create)
        .modelContainer(PreviewData.container)
}
