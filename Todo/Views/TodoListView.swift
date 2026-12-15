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
        ScrollView {
            LazyVStack(spacing: 2) {
                TodoListHeader(
                    done: viewModel.doneCount,
                    total: viewModel.items.count,
                    progress: viewModel.progress
                )
                .padding(.horizontal, 16)
                .padding(.bottom, 8)

                if viewModel.isComposing {
                    TaskComposer(
                        title: $viewModel.newTitle,
                        canAdd: viewModel.canAddItem,
                        isFocused: $isFieldFocused,
                        onSubmit: add
                    )
                    .padding(.horizontal, 16)
                    .padding(.vertical, 4)
                    .transition(.move(edge: .top).combined(with: .opacity))
                }

                ForEach(viewModel.items) { item in
                    SwipeActionsRow(isDone: item.isDone) {
                        withAnimation(.snappy) { viewModel.toggle(item) }
                    } onDelete: {
                        withAnimation(.snappy) { viewModel.delete(item) }
                    } content: {
                        TodoCard(item: item) {
                            withAnimation(.snappy) { viewModel.toggle(item) }
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
        }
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
