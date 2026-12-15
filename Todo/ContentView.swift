//
//  ContentView.swift
//  Todo
//
//  Created by Matthieu on 15/12/2026.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \TodoItem.createdAt, order: .reverse) private var items: [TodoItem]

    @State private var newTitle = ""
    @FocusState private var isFieldFocused: Bool

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        TextField("Nouvelle tâche", text: $newTitle)
                            .focused($isFieldFocused)
                            .submitLabel(.done)
                            .onSubmit(addItem)
                        Button("Ajouter", systemImage: "plus.circle.fill", action: addItem)
                            .labelStyle(.iconOnly)
                            .disabled(trimmedTitle.isEmpty)
                    }
                }

                Section {
                    ForEach(items) { item in
                        TodoRow(item: item)
                    }
                    .onDelete(perform: deleteItems)
                }
            }
            .navigationTitle("Tâches")
            .overlay {
                if items.isEmpty {
                    ContentUnavailableView(
                        "Aucune tâche",
                        systemImage: "checklist",
                        description: Text("Ajoutez votre première tâche ci-dessus.")
                    )
                }
            }
        }
    }

    private var trimmedTitle: String {
        newTitle.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func addItem() {
        let title = trimmedTitle
        guard !title.isEmpty else { return }
        withAnimation {
            modelContext.insert(TodoItem(title: title))
        }
        newTitle = ""
        isFieldFocused = true
    }

    private func deleteItems(at offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(items[index])
            }
        }
    }
}

private struct TodoRow: View {
    @Bindable var item: TodoItem

    var body: some View {
        Button {
            withAnimation { item.isDone.toggle() }
        } label: {
            HStack {
                Image(systemName: item.isDone ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(item.isDone ? Color.accentColor : Color.secondary)
                    .imageScale(.large)
                Text(item.title)
                    .strikethrough(item.isDone)
                    .foregroundStyle(item.isDone ? .secondary : .primary)
            }
        }
        .buttonStyle(.plain)
        .accessibilityValue(item.isDone ? "Terminée" : "À faire")
    }
}

#Preview {
    ContentView()
        .modelContainer(for: TodoItem.self, inMemory: true)
}
