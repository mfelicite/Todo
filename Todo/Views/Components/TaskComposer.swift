//
//  TaskComposer.swift
//  Todo
//

import SwiftUI

/// Champ de saisie d'une nouvelle tâche, avec son bouton de validation.
/// Le focus appartient à l'écran parent, qui referme la saisie quand il se perd.
struct TaskComposer: View {
    @Binding var title: String
    let canAdd: Bool
    var isFocused: FocusState<Bool>.Binding
    let onSubmit: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            TextField("Nouvelle tâche", text: $title)
                .font(.body.weight(.medium))
                .foregroundStyle(Color.ink)
                .focused(isFocused)
                .submitLabel(.done)
                .onSubmit(onSubmit)
                .onAppear { isFocused.wrappedValue = true }

            Button(action: onSubmit) {
                Image(systemName: "checkmark")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Color.onAccent)
                    .frame(width: 44, height: 44)
                    .background(Color.accentColor, in: .rect(cornerRadius: 14))
            }
            .buttonStyle(.plain)
            .disabled(!canAdd)
            .opacity(canAdd ? 1 : 0.4)
            .accessibilityLabel("Ajouter")
        }
        .padding(.leading, 18)
        .padding(.trailing, 8)
        .frame(minHeight: 60)
        .background(Color.card, in: .rect(cornerRadius: 18))
        .overlay {
            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(Color.accentColor, lineWidth: 2)
        }
    }
}
