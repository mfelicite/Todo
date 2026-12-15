//
//  TodoItemTests.swift
//  TodoTests
//

import Foundation
import SwiftData
import Testing
@testable import Todo

@MainActor
struct TodoItemTests {

    /// Un conteneur SwiftData en mémoire, isolé pour chaque test.
    private func makeContext() throws -> ModelContext {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: TodoItem.self, configurations: configuration)
        return ModelContext(container)
    }

    @Test("Valeurs par défaut de l'initialiseur")
    func defaultValues() {
        let before = Date.now
        let item = TodoItem(title: "Acheter du pain")
        let after = Date.now

        #expect(item.title == "Acheter du pain")
        #expect(item.isDone == false)
        #expect(item.createdAt >= before)
        #expect(item.createdAt <= after)
    }

    @Test("Valeurs explicites de l'initialiseur")
    func explicitValues() {
        let date = Date(timeIntervalSince1970: 1_000_000)
        let item = TodoItem(title: "Courir", isDone: true, createdAt: date)

        #expect(item.title == "Courir")
        #expect(item.isDone == true)
        #expect(item.createdAt == date)
    }

    @Test("toggle() sur isDone alterne l'état")
    func toggleDone() {
        let item = TodoItem(title: "Lire")
        item.isDone.toggle()
        #expect(item.isDone == true)
        item.isDone.toggle()
        #expect(item.isDone == false)
    }

    @Test("Insertion puis lecture dans SwiftData")
    func insertAndFetch() throws {
        let context = try makeContext()
        context.insert(TodoItem(title: "Appeler le garage"))
        try context.save()

        let items = try context.fetch(FetchDescriptor<TodoItem>())
        #expect(items.count == 1)
        #expect(items.first?.title == "Appeler le garage")
        #expect(items.first?.isDone == false)
    }

    @Test("Une modification de isDone est persistée")
    func persistDoneChange() throws {
        let context = try makeContext()
        let item = TodoItem(title: "Arroser les plantes")
        context.insert(item)
        try context.save()

        item.isDone = true
        try context.save()

        let done = try context.fetch(
            FetchDescriptor<TodoItem>(predicate: #Predicate { $0.isDone })
        )
        #expect(done.map(\.title) == ["Arroser les plantes"])
    }

    @Test("Suppression d'un élément")
    func deleteItem() throws {
        let context = try makeContext()
        let keep = TodoItem(title: "Garder")
        let remove = TodoItem(title: "Supprimer")
        context.insert(keep)
        context.insert(remove)
        try context.save()

        context.delete(remove)
        try context.save()

        let items = try context.fetch(FetchDescriptor<TodoItem>())
        #expect(items.map(\.title) == ["Garder"])
    }

    @Test("Tri par date de création")
    func sortByCreationDate() throws {
        let context = try makeContext()
        let base = Date(timeIntervalSince1970: 0)
        context.insert(TodoItem(title: "B", createdAt: base.addingTimeInterval(20)))
        context.insert(TodoItem(title: "A", createdAt: base.addingTimeInterval(10)))
        context.insert(TodoItem(title: "C", createdAt: base.addingTimeInterval(30)))
        try context.save()

        let items = try context.fetch(
            FetchDescriptor<TodoItem>(sortBy: [SortDescriptor(\.createdAt)])
        )
        #expect(items.map(\.title) == ["A", "B", "C"])
    }
}
