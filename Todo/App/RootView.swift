//
//  RootView.swift
//  Todo
//

import SwiftUI

/// Vue racine : la liste, recouverte par le splash le temps de son animation.
struct RootView: View {
    let todoList: TodoListViewModel
    let splash: SplashViewModel

    var body: some View {
        ZStack {
            TodoListView(viewModel: todoList)
            if splash.isVisible {
                SplashView(viewModel: splash)
                    .zIndex(1)
            }
        }
    }
}
