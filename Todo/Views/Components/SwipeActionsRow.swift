//
//  SwipeActionsRow.swift
//  Todo
//

import SwiftUI

/// Ligne balayable, avec des actions de la même forme que la carte
/// (mêmes coins, même hauteur) :
/// - vers la droite, la tâche est validée (ou rétablie) dès qu'on relâche ;
/// - vers la gauche, un bouton Supprimer apparaît et attend un appui.
/// Le balayage passe par un ScrollView horizontal : UIKit sépare lui-même
/// le geste horizontal du défilement vertical de la liste.
struct SwipeActionsRow<Content: View>: View {
    let isDone: Bool
    let onToggle: () -> Void
    let onDelete: () -> Void
    @ViewBuilder let content: Content

    private let actionWidth: CGFloat = 92
    private let spacing: CGFloat = 10
    /// Décalage horizontal où la carte remplit la ligne.
    private var cardOffset: CGFloat { actionWidth + spacing }

    @State private var position = ScrollPosition()
    // Part sur la carte : avant la première mesure, la ligne n'est pas « sur l'action ».
    @State private var offsetX: CGFloat = 92 + 10

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: spacing) {
                toggleAction

                content
                    .containerRelativeFrame(.horizontal)

                deleteAction
            }
            // Toutes les cellules prennent la hauteur de la carte.
            .fixedSize(horizontal: false, vertical: true)
            // Laisse de la place à l'ombre de la carte, que le ScrollView rognerait.
            .padding(.vertical, 4)
            .scrollTargetLayout()
        }
        .scrollIndicators(.hidden)
        .scrollTargetBehavior(.viewAligned)
        .scrollPosition($position)
        // Les deux actions ont la même largeur : centrer revient à montrer la carte.
        .defaultScrollAnchor(.center)
        .onScrollGeometryChange(for: CGFloat.self) { geometry in
            geometry.contentOffset.x
        } action: { _, newValue in
            offsetX = newValue
        }
        .onAppear {
            // Une ligne insérée (nouvelle tâche) ne reçoit pas toujours
            // defaultScrollAnchor : on la place explicitement sur la carte.
            position.scrollTo(x: cardOffset)
        }
        .onScrollPhaseChange { oldPhase, newPhase in
            // Balayage relâché par l'utilisateur, ligne arrêtée sur l'action
            // de gauche : on valide puis on ramène la carte.
            guard SwipeToggleRule.shouldToggle(
                userWasScrolling: oldPhase == .interacting || oldPhase == .decelerating,
                isIdle: newPhase == .idle,
                offset: offsetX,
                cardOffset: cardOffset
            ) else { return }
            onToggle()
            Task {
                try? await Task.sleep(for: .milliseconds(150))
                withAnimation(.snappy) { position.scrollTo(x: cardOffset) }
            }
        }
        .accessibilityAction(named: "Supprimer", onDelete)
    }

    private var toggleAction: some View {
        VStack(spacing: 4) {
            Image(systemName: isDone ? "arrow.uturn.backward" : "checkmark")
                .font(.system(size: 18, weight: .bold))
            Text(isDone ? "Rétablir" : "Terminer")
                .font(.caption.weight(.semibold))
        }
        .foregroundStyle(Color.onAccent)
        .frame(width: actionWidth)
        .frame(maxHeight: .infinity)
        .background(Color.accentColor, in: .rect(cornerRadius: 18))
        .accessibilityHidden(true)
    }

    private var deleteAction: some View {
        Button(role: .destructive, action: onDelete) {
            VStack(spacing: 4) {
                Image(systemName: "trash")
                    .font(.system(size: 18, weight: .semibold))
                Text("Supprimer")
                    .font(.caption.weight(.semibold))
            }
            .foregroundStyle(.white)
            .frame(width: actionWidth)
            .frame(maxHeight: .infinity)
            .background(Color.danger, in: .rect(cornerRadius: 18))
        }
        .buttonStyle(.plain)
    }
}
