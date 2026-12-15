//
//  TodoCard.swift
//  Todo
//

import SwiftUI

/// Carte d'une tâche : case à cocher et titre. Un appui bascule la tâche.
struct TodoCard: View {
    let item: TodoItem
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: 12) {
                CheckBox(isOn: item.isDone)
                    .frame(width: 44, height: 44)
                Text(item.title)
                    .font(.body.weight(item.isDone ? .regular : .medium))
                    .strikethrough(item.isDone)
                    .foregroundStyle(item.isDone ? Color.inkMuted : Color.ink)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .padding(.leading, 8)
            .padding(.trailing, 16)
            .padding(.vertical, 8)
            .frame(minHeight: 60)
            .background(item.isDone ? Color.cardDone : Color.card, in: .rect(cornerRadius: 18))
            .shadow(color: .black.opacity(item.isDone ? 0 : 0.06), radius: 3, y: 1)
            .contentShape(.rect(cornerRadius: 18))
        }
        .buttonStyle(.plain)
        .accessibilityValue(item.isDone ? "Terminée" : "À faire")
    }
}
