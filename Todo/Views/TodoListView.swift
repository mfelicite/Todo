//
//  TodoListView.swift
//  Todo
//
//  Created by Matthieu on 15/12/2026.
//

import SwiftUI
import SwiftData

struct TodoListView: View {
    @Bindable var viewModel: TodoListViewModel
    @FocusState private var isFieldFocused: Bool

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        TextField("Nouvelle tâche", text: $viewModel.newTitle)
                            .focused($isFieldFocused)
                            .submitLabel(.done)
                            .onSubmit(add)
                        Button("Ajouter", systemImage: "plus.circle.fill", action: add)
                            .labelStyle(.iconOnly)
                            .disabled(!viewModel.canAddItem)
                    }
                }

                Section {
                    ForEach(viewModel.items) { item in
                        TodoRow(item: item) {
                            withAnimation { viewModel.toggle(item) }
                        }
                    }
                    .onDelete { offsets in
                        withAnimation { viewModel.deleteItems(at: offsets) }
                    }
                }
            }
            .navigationTitle("Tâches")
            .overlay {
                if viewModel.items.isEmpty {
                    ContentUnavailableView(
                        "Aucune tâche",
                        systemImage: "checklist",
                        description: Text("Ajoutez votre première tâche ci-dessus.")
                    )
                }
            }
        }
    }

    private func add() {
        withAnimation { viewModel.addItem() }
        isFieldFocused = true
    }
}

private struct TodoRow: View {
    let item: TodoItem
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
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
    let container = try! ModelContainer(
        for: TodoItem.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    TodoListView(viewModel: TodoListViewModel(modelContext: container.mainContext))
        .modelContainer(container)
}
