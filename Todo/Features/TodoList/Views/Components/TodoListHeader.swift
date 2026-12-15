//
//  TodoListHeader.swift
//  Todo
//

import SwiftUI

/// Titre de l'écran, suivi du bandeau de progression dès qu'il y a une tâche.
struct TodoListHeader: View {
    let done: Int
    let total: Int
    let progress: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("À faire")
                .font(.system(.largeTitle, design: .rounded, weight: .bold))
                .foregroundStyle(Color.ink)
                .accessibilityAddTraits(.isHeader)

            if total > 0 {
                ProgressBanner(done: done, total: total, progress: progress)
            }
        }
        .padding(.top, 16)
        .padding(.horizontal, 4)
    }
}

#Preview {
    TodoListHeader(done: 2, total: 5, progress: 0.4)
        .padding()
        .background(Color.paper)
}
