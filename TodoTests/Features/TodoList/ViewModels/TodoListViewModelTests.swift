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

    // Le ViewModel n'utilise que `container.mainContext`, qui ne retient pas son
    // conteneur : on garde donc le conteneur en propriété pour toute la durée du test.
    // Swift Testing crée une nouvelle instance (donc une base vide) par test.
    let container: ModelContainer
    let viewModel: TodoListViewModel

    init() throws {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        container = try ModelContainer(for: TodoItem.self, configurations: configuration)
        viewModel = TodoListViewModel(modelContext: container.mainContext)
    }

    /// Insère des tâches avec des dates explicites (évite les égalités de createdAt).
    private func seed(_ titles: [String]) throws {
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
        viewModel.newTitle = title
        #expect(viewModel.canAddItem == expected)
    }

    @Test("addItem insère le titre nettoyé et vide le champ")
    func addItemTrimsAndClears() throws {
        viewModel.newTitle = "  Acheter du pain \n"
        viewModel.addItem()

        #expect(viewModel.items.map(\.title) == ["Acheter du pain"])
        #expect(viewModel.items.first?.isDone == false)
        #expect(viewModel.newTitle.isEmpty)
    }

    @Test("addItem ne fait rien si le titre est vide")
    func addItemIgnoresBlankTitle() throws {
        viewModel.newTitle = "   "
        viewModel.addItem()

        #expect(viewModel.items.isEmpty)
        #expect(viewModel.newTitle == "   ")
    }

    @Test("addItem persiste dans SwiftData")
    func addItemPersists() throws {
        viewModel.newTitle = "Appeler le garage"
        viewModel.addItem()

        let stored = try container.mainContext.fetch(FetchDescriptor<TodoItem>())
        #expect(stored.map(\.title) == ["Appeler le garage"])
    }

    @Test("Les tâches sont triées de la plus récente à la plus ancienne")
    func itemsSortedNewestFirst() throws {
        try seed(["Ancienne", "Moyenne", "Récente"])
        viewModel.fetchItems()

        #expect(viewModel.items.map(\.title) == ["Récente", "Moyenne", "Ancienne"])
    }

    @Test("Le ViewModel charge les tâches existantes à l'init")
    func initFetchesExistingItems() throws {
        try seed(["Déjà là"])

        let freshViewModel = TodoListViewModel(modelContext: container.mainContext)
        #expect(freshViewModel.items.map(\.title) == ["Déjà là"])
    }

    @Test("toggle alterne isDone et persiste")
    func toggleFlipsDone() throws {
        try seed(["Lire"])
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
        try seed(["A", "B", "C"])
        viewModel.fetchItems()
        // Ordre affiché : C, B, A

        viewModel.deleteItems(at: IndexSet([0, 2]))

        #expect(viewModel.items.map(\.title) == ["B"])
        let stored = try container.mainContext.fetch(FetchDescriptor<TodoItem>())
        #expect(stored.map(\.title) == ["B"])
    }

    @Test("deleteItems ignore les indices hors bornes")
    func deleteItemsIgnoresOutOfBounds() throws {
        try seed(["A", "B"])
        viewModel.fetchItems()

        viewModel.deleteItems(at: IndexSet([5]))

        #expect(viewModel.items.map(\.title) == ["B", "A"])
    }

    @Test("delete supprime la tâche donnée")
    func deleteSingleItem() throws {
        try seed(["Garder", "Supprimer"])
        viewModel.fetchItems()
        let target = try #require(viewModel.items.first { $0.title == "Supprimer" })

        viewModel.delete(target)

        #expect(viewModel.items.map(\.title) == ["Garder"])
    }

    @Test("doneCount et progress reflètent les tâches terminées")
    func progressCountsDoneItems() throws {
        #expect(viewModel.doneCount == 0)
        #expect(viewModel.progress == 0)

        try seed(["A", "B", "C", "D"])
        viewModel.fetchItems()
        viewModel.toggle(viewModel.items[0])

        #expect(viewModel.doneCount == 1)
        #expect(viewModel.progress == 0.25)
    }

    @Test("La saisie s'ouvre puis se referme si le champ est vide")
    func composingOpensAndClosesWhenEmpty() throws {
        #expect(viewModel.isComposing == false)

        viewModel.startComposing()
        #expect(viewModel.isComposing)

        viewModel.newTitle = "   "
        viewModel.endComposingIfEmpty()
        #expect(viewModel.isComposing == false)
        #expect(viewModel.newTitle.isEmpty)
    }

    @Test("Une nouvelle tâche n'est pas faite")
    func newItemIsNotDone() throws {
        viewModel.newTitle = "Arroser les plantes"
        viewModel.addItem()

        let item = try #require(viewModel.items.first)
        #expect(item.isDone == false)
        #expect(viewModel.doneCount == 0)
    }

    @Test("addItem referme la saisie")
    func addItemEndsComposing() throws {
        viewModel.startComposing()
        viewModel.newTitle = "Arroser les plantes"

        viewModel.addItem()

        #expect(viewModel.isComposing == false)
        #expect(viewModel.items.map(\.title) == ["Arroser les plantes"])
    }

    @Test("La saisie reste ouverte tant qu'un titre est en cours")
    func composingStaysOpenWithText() throws {
        viewModel.startComposing()
        viewModel.newTitle = "Arroser les plantes"

        viewModel.endComposingIfEmpty()

        #expect(viewModel.isComposing)
        #expect(viewModel.newTitle == "Arroser les plantes")
    }
}
