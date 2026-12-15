//
//  TodoListView.swift
//  Todo
//
//  Created by Matthieu on 15/12/2026.
//

import SwiftUI
import SwiftData

/// Écran principal, direction visuelle « Bloc » : une carte par tâche,
/// un bandeau de progression et un bouton + flottant qui ouvre la saisie.
/// Les couleurs viennent de l'Asset Catalog (variantes claire et sombre).
struct TodoListView: View {
    @Bindable var viewModel: TodoListViewModel
    @FocusState private var isFieldFocused: Bool

    var body: some View {
        List {
            TodoListHeader(
                done: viewModel.doneCount,
                total: viewModel.items.count,
                progress: viewModel.progress
            )
            .cardRow(top: 0, bottom: 10)

            if viewModel.isComposing {
                TaskComposer(
                    title: $viewModel.newTitle,
                    canAdd: viewModel.canAddItem,
                    isFocused: $isFieldFocused,
                    onSubmit: add
                )
                .cardRow()
                .transition(.move(edge: .top).combined(with: .opacity))
            }

            ForEach(viewModel.items) { item in
                TodoCard(item: item) {
                    withAnimation(.snappy) { viewModel.toggle(item) }
                }
                .cardRow()
            }
            // Suppression native de List : balayer vers la gauche.
            .onDelete { offsets in
                withAnimation { viewModel.deleteItems(at: offsets) }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .contentMargins(.bottom, 96, for: .scrollContent)
        .background(Color.paper)
        .overlay {
            if viewModel.items.isEmpty && !viewModel.isComposing {
                EmptyState()
            }
        }
        .overlay(alignment: .bottomTrailing) {
            if !viewModel.isComposing {
                FloatingAddButton {
                    withAnimation(.snappy) { viewModel.startComposing() }
                }
                .padding(.trailing, 20)
                .padding(.bottom, 12)
                .transition(.scale.combined(with: .opacity))
            }
        }
        .onChange(of: isFieldFocused) { _, focused in
            if !focused {
                withAnimation(.snappy) { viewModel.endComposingIfEmpty() }
            }
        }
    }

    private func add() {
        guard viewModel.canAddItem else {
            // Valider un champ vide referme la saisie.
            isFieldFocused = false
            return
        }
        // Ajouter referme la saisie et fait réapparaître le bouton +.
        isFieldFocused = false
        withAnimation(.snappy) { viewModel.addItem() }
    }
}

private extension View {
    /// Ligne de liste sans fond ni séparateur, pour poser une carte sur le fond de l'écran.
    func cardRow(top: CGFloat = 5, bottom: CGFloat = 5) -> some View {
        listRowInsets(EdgeInsets(top: top, leading: 16, bottom: bottom, trailing: 16))
            .listRowSeparator(.hidden)
            .listRowBackground(Color.clear)
    }
}

#Preview("Avec des tâches") {
    let container = try! ModelContainer(
        for: TodoItem.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let context = container.mainContext
    context.insert(TodoItem(title: "Rendre le livre à la bibliothèque", isDone: true))
    context.insert(TodoItem(title: "Réserver le train pour Lyon", isDone: true))
    context.insert(TodoItem(title: "Payer la facture d'électricité"))
    context.insert(TodoItem(title: "Appeler le plombier"))
    context.insert(TodoItem(title: "Acheter du pain"))
    return TodoListView(viewModel: TodoListViewModel(modelContext: context))
        .modelContainer(container)
}

#Preview("Liste vide") {
    let container = try! ModelContainer(
        for: TodoItem.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    TodoListView(viewModel: TodoListViewModel(modelContext: container.mainContext))
        .modelContainer(container)
}
