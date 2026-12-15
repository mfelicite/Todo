//
//  TodoListViewModel.swift
//  Todo
//

import Foundation
import Observation
import SwiftData

/// Porte la logique de la liste : lecture triée, ajout, bascule et suppression.
/// La vue se contente d'afficher `items` et d'appeler ces méthodes.
@Observable
final class TodoListViewModel {
    private let modelContext: ModelContext

    /// Tâches triées de la plus récente à la plus ancienne.
    private(set) var items: [TodoItem] = []

    /// Texte du champ de saisie.
    var newTitle = ""

    var canAddItem: Bool {
        !trimmedTitle.isEmpty
    }

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        fetchItems()
    }

    /// Ajoute une tâche avec `newTitle` (espaces retirés), puis vide le champ.
    /// Ne fait rien si le titre est vide.
    func addItem() {
        let title = trimmedTitle
        guard !title.isEmpty else { return }
        modelContext.insert(TodoItem(title: title))
        newTitle = ""
        saveAndRefresh()
    }

    func toggle(_ item: TodoItem) {
        item.isDone.toggle()
        saveAndRefresh()
    }

    /// Supprime les tâches aux positions données de `items`.
    func deleteItems(at offsets: IndexSet) {
        for index in offsets where items.indices.contains(index) {
            modelContext.delete(items[index])
        }
        saveAndRefresh()
    }

    func delete(_ item: TodoItem) {
        modelContext.delete(item)
        saveAndRefresh()
    }

    /// Relit les tâches depuis le ModelContext.
    func fetchItems() {
        let descriptor = FetchDescriptor<TodoItem>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        items = (try? modelContext.fetch(descriptor)) ?? []
    }

    private var trimmedTitle: String {
        newTitle.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func saveAndRefresh() {
        try? modelContext.save()
        fetchItems()
    }
}
