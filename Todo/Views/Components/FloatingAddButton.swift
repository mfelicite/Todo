//
//  FloatingAddButton.swift
//  Todo
//

import SwiftUI

/// Bouton + flottant qui ouvre la saisie d'une tâche.
/// Sa position (coin bas droit) est fixée par l'écran parent.
struct FloatingAddButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(Color.onAccent)
                .frame(width: 64, height: 64)
                .background(Color.accentColor, in: .rect(cornerRadius: 22))
                .shadow(color: Color.accentColor.opacity(0.35), radius: 10, y: 8)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Ajouter une tâche")
    }
}

#Preview {
    FloatingAddButton {}
        .padding()
}
