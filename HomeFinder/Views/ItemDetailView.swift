import SwiftUI
import SwiftData

struct ItemDetailView: View {
    @Bindable var item: Item
    @State private var showingEdit = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if let photoData = item.photoData, let uiImage = UIImage(data: photoData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }

                VStack(alignment: .leading, spacing: 12) {
                    DetailRow(icon: "mappin.and.ellipse", title: "Place") {
                        Text(item.location?.displayTitle ?? "Not set")
                    }

                    if !item.tags.isEmpty {
                        DetailRow(icon: "tag", title: "Tags") {
                            Text(item.tagsDisplay)
                        }
                    }

                    if !item.notes.isEmpty {
                        DetailRow(icon: "note.text", title: "Notes") {
                            Text(item.notes)
                        }
                    }

                    DetailRow(icon: "clock", title: "Updated") {
                        Text(item.updatedAt.formatted(date: .abbreviated, time: .shortened))
                    }
                }
                .padding(.horizontal, 4)
            }
            .padding()
        }
        .navigationTitle(item.name.isEmpty ? "Item" : item.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Edit") { showingEdit = true }
            }
        }
        .sheet(isPresented: $showingEdit) {
            ItemEditView(mode: .edit(item))
        }
    }
}

private struct DetailRow<Content: View>: View {
    let icon: String
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(.tint)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                content
                    .font(.body)
            }
            Spacer()
        }
    }
}
