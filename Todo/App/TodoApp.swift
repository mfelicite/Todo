//
//  TodoApp.swift
//  Todo
//
//  Created by Matthieu on 15/12/2026.
//

import SwiftUI
import SwiftData

@main
struct TodoApp: App {
    private let container: ModelContainer
    @State private var viewModel: TodoListViewModel
    @State private var splash = SplashViewModel()

    init() {
        do {
            container = try ModelContainer(for: TodoItem.self)
        } catch {
            fatalError("Impossible de créer le ModelContainer : \(error)")
        }
        _viewModel = State(initialValue: TodoListViewModel(modelContext: container.mainContext))
    }

    var body: some Scene {
        WindowGroup {
            RootView(todoList: viewModel, splash: splash)
        }
        .modelContainer(container)
    }
}
