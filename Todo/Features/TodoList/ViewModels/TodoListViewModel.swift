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

    /// Vrai quand le champ de saisie est affiché en haut de la liste.
    private(set) var isComposing = false

    var canAddItem: Bool {
        !trimmedTitle.isEmpty
    }

    /// Nombre de tâches terminées.
    var doneCount: Int {
        items.filter(\.isDone).count
    }

    /// Part des tâches terminées, de 0 à 1 (0 si la liste est vide).
    var progress: Double {
        items.isEmpty ? 0 : Double(doneCount) / Double(items.count)
    }

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        fetchItems()
    }

    /// Ajoute une tâche avec `newTitle` (espaces retirés), vide le champ
    /// et referme la saisie. Ne fait rien si le titre est vide.
    func addItem() {
        let title = trimmedTitle
        guard !title.isEmpty else { return }
        modelContext.insert(TodoItem(title: title))
        newTitle = ""
        isComposing = false
        saveAndRefresh()
    }

    /// Affiche le champ de saisie.
    func startComposing() {
        isComposing = true
    }

    /// Masque le champ de saisie s'il ne contient rien d'utile,
    /// pour ne jamais perdre un titre en cours de frappe.
    func endComposingIfEmpty() {
        guard trimmedTitle.isEmpty else { return }
        newTitle = ""
        isComposing = false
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
