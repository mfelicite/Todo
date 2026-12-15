//
//  TodoListViewModelTests.swift
//  TodoTests
//

import Foundation
import SwiftData
import Testing
@testable import Todo

@MainActor
struct TodoListViewModelTests {

    /// Le conteneur doit rester en vie pendant le test : on le renvoie avec le ViewModel.
    private func makeSUT() throws -> (container: ModelContainer, viewModel: TodoListViewModel) {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: TodoItem.self, configurations: configuration)
        return (container, TodoListViewModel(modelContext: container.mainContext))
    }

    /// Insère des tâches avec des dates explicites (évite les égalités de createdAt).
    private func seed(_ titles: [String], in container: ModelContainer) throws {
        let base = Date(timeIntervalSince1970: 0)
        for (offset, title) in titles.enumerated() {
            container.mainContext.insert(
                TodoItem(title: title, createdAt: base.addingTimeInterval(Double(offset)))
            )
        }
        try container.mainContext.save()
    }

    @Test("La liste est vide au départ")
    func startsEmpty() throws {
        let (_, viewModel) = try makeSUT()
        #expect(viewModel.items.isEmpty)
        #expect(viewModel.newTitle.isEmpty)
        #expect(viewModel.canAddItem == false)
    }

    @Test("canAddItem ignore les espaces", arguments: [
        ("", false),
        ("   ", false),
        ("\n\t ", false),
        ("Pain", true),
        ("  Pain  ", true),
    ])
    func canAddItem(title: String, expected: Bool) throws {
        let (_, viewModel) = try makeSUT()
        viewModel.newTitle = title
        #expect(viewModel.canAddItem == expected)
    }

    @Test("addItem insère le titre nettoyé et vide le champ")
    func addItemTrimsAndClears() throws {
        let (_, viewModel) = try makeSUT()
        viewModel.newTitle = "  Acheter du pain \n"
        viewModel.addItem()

        #expect(viewModel.items.map(\.title) == ["Acheter du pain"])
        #expect(viewModel.items.first?.isDone == false)
        #expect(viewModel.newTitle.isEmpty)
    }

    @Test("addItem ne fait rien si le titre est vide")
    func addItemIgnoresBlankTitle() throws {
        let (_, viewModel) = try makeSUT()
        viewModel.newTitle = "   "
        viewModel.addItem()

        #expect(viewModel.items.isEmpty)
        #expect(viewModel.newTitle == "   ")
    }

    @Test("addItem persiste dans SwiftData")
    func addItemPersists() throws {
        let (container, viewModel) = try makeSUT()
        viewModel.newTitle = "Appeler le garage"
        viewModel.addItem()

        let stored = try container.mainContext.fetch(FetchDescriptor<TodoItem>())
        #expect(stored.map(\.title) == ["Appeler le garage"])
    }

    @Test("Les tâches sont triées de la plus récente à la plus ancienne")
    func itemsSortedNewestFirst() throws {
        let (container, viewModel) = try makeSUT()
        try seed(["Ancienne", "Moyenne", "Récente"], in: container)
        viewModel.fetchItems()

        #expect(viewModel.items.map(\.title) == ["Récente", "Moyenne", "Ancienne"])
    }

    @Test("Le ViewModel charge les tâches existantes à l'init")
    func initFetchesExistingItems() throws {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: TodoItem.self, configurations: configuration)
        try seed(["Déjà là"], in: container)

        let viewModel = TodoListViewModel(modelContext: container.mainContext)
        #expect(viewModel.items.map(\.title) == ["Déjà là"])
    }

    @Test("toggle alterne isDone et persiste")
    func toggleFlipsDone() throws {
        let (container, viewModel) = try makeSUT()
        try seed(["Lire"], in: container)
        viewModel.fetchItems()
        let item = try #require(viewModel.items.first)

        viewModel.toggle(item)
        #expect(item.isDone == true)
        let done = try container.mainContext.fetch(
            FetchDescriptor<TodoItem>(predicate: #Predicate { $0.isDone })
        )
        #expect(done.count == 1)

        viewModel.toggle(item)
        #expect(item.isDone == false)
    }

    @Test("deleteItems supprime aux positions de items")
    func deleteItemsAtOffsets() throws {
        let (container, viewModel) = try makeSUT()
        try seed(["A", "B", "C"], in: container)
        viewModel.fetchItems()
        // Ordre affiché : C, B, A

        viewModel.deleteItems(at: IndexSet([0, 2]))

        #expect(viewModel.items.map(\.title) == ["B"])
        let stored = try container.mainContext.fetch(FetchDescriptor<TodoItem>())
        #expect(stored.map(\.title) == ["B"])
    }

    @Test("deleteItems ignore les indices hors bornes")
    func deleteItemsIgnoresOutOfBounds() throws {
        let (container, viewModel) = try makeSUT()
        try seed(["A", "B"], in: container)
        viewModel.fetchItems()

        viewModel.deleteItems(at: IndexSet([5]))

        #expect(viewModel.items.map(\.title) == ["B", "A"])
    }

    @Test("delete supprime la tâche donnée")
    func deleteSingleItem() throws {
        let (container, viewModel) = try makeSUT()
        try seed(["Garder", "Supprimer"], in: container)
        viewModel.fetchItems()
        let target = try #require(viewModel.items.first { $0.title == "Supprimer" })

        viewModel.delete(target)

        #expect(viewModel.items.map(\.title) == ["Garder"])
    }
}
