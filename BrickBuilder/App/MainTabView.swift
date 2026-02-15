import SwiftUI

/// Root tab view with three main sections: Scan, Inventory, and Build.
struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            ScannerView()
                .tabItem {
                    Label("Scan", systemImage: "camera.viewfinder")
                }
                .tag(0)

            InventoryView()
                .tabItem {
                    Label("My Pieces", systemImage: "tray.full.fill")
                }
                .tag(1)

            BuilderView()
                .tabItem {
                    Label("Build", systemImage: "hammer.fill")
                }
                .tag(2)
        }
        .tint(.blue)
    }
}
