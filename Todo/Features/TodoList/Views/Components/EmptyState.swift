//
//  EmptyState.swift
//  Todo
//

import SwiftUI

/// Message affiché quand la liste ne contient aucune tâche.
struct EmptyState: View {
    var body: some View {
        VStack(spacing: 10) {
            illustration
                .padding(.bottom, 12)
            Text("Table rase")
                .font(.system(.title2, design: .rounded, weight: .bold))
                .foregroundStyle(Color.ink)
            Text("Touche + pour noter ta première tâche.")
                .font(.subheadline)
                .foregroundStyle(Color.inkMuted)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 48)
        .accessibilityElement(children: .combine)
    }

    private var illustration: some View {
        VStack(spacing: 6) {
            ForEach(0..<2, id: \.self) { _ in
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.cardDone)
                    .frame(width: 92, height: 22)
            }
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(Color.accentColor, style: StrokeStyle(lineWidth: 2, dash: [5, 4]))
                .frame(width: 92, height: 22)
                .overlay {
                    Image(systemName: "plus")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Color.accentColor)
                }
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    EmptyState()
}
