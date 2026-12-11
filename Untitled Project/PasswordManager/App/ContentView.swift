import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = VaultViewModel()
    @State private var items: [PasswordItem] = ContentView.loadItems()
    @State private var showingNewEntry = false
    @State private var selectedItem: PasswordItem?

    private static let storageKey = "saved_password_items"

    var body: some View {
        NavigationStack {
            List {
                if items.isEmpty {
                    ContentUnavailableView(
                        "Keine Einträge",
                        systemImage: "key.slash",
                        description: Text("Tippe oben rechts auf +, um einen geschützten Eintrag anzulegen.")
                    )
                } else {
                    ForEach(items) { item in
                        Button {
                            selectedItem = item
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.title)
                                        .font(.headline)
                                    if !item.username.isEmpty {
                                        Text(item.username)
                                            .font(.subheadline)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                Spacer()
                                Text(item.password)
                                    .foregroundStyle(.secondary)
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundStyle(.tertiary)
                            }
                        }
                        .tint(.primary)
                    }
                }
            }
            .navigationTitle("Passwörter")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingNewEntry = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingNewEntry) {
                NewEntryView(viewModel: viewModel) { newItem in
                    items.insert(newItem, at: 0)
                }
            }
            .navigationDestination(item: $selectedItem) { item in
                PasswordDetailView(
                    item: item,
                    viewModel: viewModel,
                    onDelete: { deletedItem in
                        items.removeAll { $0.id == deletedItem.id }
                        selectedItem = nil
                    },
                    onRecreate: { oldItem, newItem in
                        if let index = items.firstIndex(where: { $0.id == oldItem.id }) {
                            items[index] = newItem
                        } else {
                            items.insert(newItem, at: 0)
                        }
                        selectedItem = nil
                    }
                )
            }
        }
        .tint(.green)
        .onChange(of: items) { _, newItems in
            ContentView.saveItems(newItems)
        }
    }

    private static func saveItems(_ items: [PasswordItem]) {
        if let data = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private static func loadItems() -> [PasswordItem] {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([PasswordItem].self, from: data)
        else {
            return []
        }
        return decoded
    }
}

#Preview {
    ContentView()
}
