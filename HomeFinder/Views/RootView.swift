import SwiftUI

struct RootView: View {
    var body: some View {
        TabView {
            ItemsListView()
                .tabItem {
                    Label("Items", systemImage: "shippingbox")
                }

            LocationsListView()
                .tabItem {
                    Label("Places", systemImage: "square.grid.2x2")
                }
        }
    }
}

#Preview {
    RootView()
        .modelContainer(PreviewData.container)
}
