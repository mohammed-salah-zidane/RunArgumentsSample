//
//  ContentView.swift
//  RunArgumentSampleR
//
//  Created by Mohamed Salah on 21/01/2026.
//

import SwiftUI
import CoreData

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Item.timestamp, ascending: true)],
        animation: .default)
    private var items: FetchedResults<Item>

    @State private var users: [User] = []
    @State private var isLoadingUsers = false
    private let dataService: DataServiceProtocol = DataServiceFactory.makeDataService()

    var body: some View {
        NavigationView {
            List {
                configurationSection
                coreDataSection
                usersSection
            }
            .toolbar {
#if os(iOS)
                ToolbarItem(placement: .navigationBarTrailing) {
                    EditButton()
                }
#endif
                ToolbarItem {
                    Button(action: addItem) {
                        Label("Add Item", systemImage: "plus")
                    }
                }
            }
            .navigationTitle("Launch Arguments Demo")
            Text("Select an item")
        }
        .task {
            await loadUsers()
        }
    }

    private var configurationSection: some View {
        Section("Configuration") {
            ConfigurationRow(title: "Mock Data", isEnabled: AppConfiguration.shared.useMockData)
            #if DEBUG
            ConfigurationRow(title: "Debug Logging", isEnabled: AppConfiguration.shared.enableDebugLogging)
            #endif
            ConfigurationRow(title: "Animations Disabled", isEnabled: AppConfiguration.shared.disableAnimations)

            HStack {
                Text("API URL")
                    .foregroundColor(.secondary)
                Spacer()
                Text(AppConfiguration.shared.apiBaseURL)
                    .font(.caption)
                    .foregroundColor(.blue)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
        }
    }

    private var coreDataSection: some View {
        Section("Items") {
            ForEach(items) { item in
                NavigationLink {
                    Text("Item at \(item.timestamp!, formatter: itemFormatter)")
                } label: {
                    Text(item.timestamp!, formatter: itemFormatter)
                }
            }
            .onDelete(perform: deleteItems)
        }
    }

    private var usersSection: some View {
        Section {
            if isLoadingUsers {
                HStack {
                    ProgressView()
                    Text("Loading...")
                        .foregroundColor(.secondary)
                }
            } else {
                ForEach(users) { user in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(user.name)
                            .font(.headline)
                        Text(user.email)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }

                Button(action: { Task { await loadUsers() } }) {
                    Label("Reload", systemImage: "arrow.clockwise")
                }
            }
        } header: {
            Text(AppConfiguration.shared.useMockData ? "Users (Mock Data)" : "Users (Network)")
        }
    }

    private func addItem() {
        withAnimation {
            let newItem = Item(context: viewContext)
            newItem.timestamp = Date()

            do {
                try viewContext.save()
            } catch {
                print("Failed to save item: \(error.localizedDescription)")
            }
        }
    }

    private func deleteItems(offsets: IndexSet) {
        withAnimation {
            offsets.map { items[$0] }.forEach(viewContext.delete)

            do {
                try viewContext.save()
            } catch {
                print("Failed to delete items: \(error.localizedDescription)")
            }
        }
    }

    private func loadUsers() async {
        isLoadingUsers = true
        defer { isLoadingUsers = false }

        do {
            users = try await dataService.fetchUsers()
        } catch {
            print("Failed to load users: \(error.localizedDescription)")
        }
    }
}

private struct ConfigurationRow: View {
    let title: String
    let isEnabled: Bool

    var body: some View {
        HStack {
            Text(title)
                .foregroundColor(.secondary)
            Spacer()
            Image(systemName: isEnabled ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundColor(isEnabled ? .green : .gray)
        }
    }
}

private let itemFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateStyle = .short
    formatter.timeStyle = .medium
    return formatter
}()

#Preview {
    ContentView().environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
