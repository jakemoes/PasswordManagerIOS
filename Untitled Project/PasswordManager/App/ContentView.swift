import SwiftUI

struct ContentView: View {
    @State private var items: [PasswordItem] = [
        PasswordItem(title: "GitHub", username: "mhuber", password: "••••"),
        PasswordItem(title: "Moodle FH", username: "maria.huber", password: "••••"),
        PasswordItem(title: "WLAN Zuhause", username: "", password: "••••")
    ]
    @State private var isShowingNewEntry = false
    @State private var selectedItem: PasswordItem?

    var body: some View {
        NavigationStack {
            PasswordListView(
                items: items,
                onAddTapped: {
                    isShowingNewEntry = true
                },
                onSelectItem: { item in
                    selectedItem = item
                }
            )
            .navigationDestination(item: $selectedItem) { item in
                PasswordDetailView(item: item) { deletedItem in
                    items.removeAll { $0.id == deletedItem.id }
                }
            }
        }
        .sheet(isPresented: $isShowingNewEntry) {
            NewEntryView { newItem in
                items.append(newItem)
            }
        }
    }
}

#Preview {
    ContentView()
}
