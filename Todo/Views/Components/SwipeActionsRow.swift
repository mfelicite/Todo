//
//  SwipeActionsRow.swift
//  Todo
//

import SwiftUI

/// Ligne balayable dans les deux sens, avec des actions de la même forme que
/// la carte (mêmes coins, même hauteur) :
/// - vers la droite, Terminer (ou Rétablir) ; vers la gauche, Supprimer ;
/// - un balayage partiel révèle le bouton, qu'on touche ensuite ;
/// - un balayage au-delà de la moitié de la ligne étire le bouton jusqu'au
///   bout et déclenche l'action au relâché.
///
/// Le balayage passe par un ScrollView horizontal : UIKit sépare lui-même
/// le geste horizontal du défilement vertical de la liste. La ligne contient
/// [zone gauche | carte | zone droite], chacune large comme la ligne, et
/// `SwipeSnapBehavior` choisit où elle s'arrête (voir `SwipeRule`).
struct SwipeActionsRow<Content: View>: View {
    let isDone: Bool
    let onToggle: () -> Void
    let onDelete: () -> Void
    @ViewBuilder let content: Content

    private let spacing = SwipeRule.spacing

    @State private var position = ScrollPosition()
    @State private var rowWidth: CGFloat = 0
    @State private var offsetX: CGFloat = 0

    /// Décalage horizontal où la carte remplit la ligne.
    private var cardOffset: CGFloat { rowWidth + spacing }
    /// Distance depuis la carte : négative vers Terminer, positive vers Supprimer.
    private var distance: CGFloat { rowWidth > 0 ? offsetX - cardOffset : 0 }
    private var isPastFullThreshold: Bool {
        SwipeRule.isPastFullThreshold(distance: distance, rowWidth: rowWidth)
    }

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: spacing) {
                actionZone(
                    exposed: -distance - spacing,
                    alignment: .trailing,
                    color: .accentColor,
                    foreground: .onAccent,
                    systemImage: isDone ? "arrow.uturn.backward" : "checkmark",
                    title: isDone ? "Rétablir" : "Terminer",
                    action: toggle
                )

                content
                    .containerRelativeFrame(.horizontal)

                actionZone(
                    exposed: distance - spacing,
                    alignment: .leading,
                    color: .danger,
                    foreground: .white,
                    systemImage: "trash",
                    title: "Supprimer",
                    action: onDelete
                )
            }
            // Toutes les cellules prennent la hauteur de la carte.
            .fixedSize(horizontal: false, vertical: true)
            // Laisse de la place à l'ombre de la carte, que le ScrollView rognerait.
            .padding(.vertical, 4)
        }
        .scrollIndicators(.hidden)
        .scrollTargetBehavior(SwipeSnapBehavior(rowWidth: rowWidth))
        .scrollPosition($position)
        // Les deux zones ont la même largeur : centrer revient à montrer la carte.
        .defaultScrollAnchor(.center)
        .onScrollGeometryChange(for: CGFloat.self) { geometry in
            geometry.containerSize.width
        } action: { _, newWidth in
            rowWidth = newWidth
            // Une ligne insérée (nouvelle tâche) ou redimensionnée revient sur la carte.
            position.scrollTo(x: newWidth + spacing)
        }
        .onScrollGeometryChange(for: CGFloat.self) { geometry in
            geometry.contentOffset.x
        } action: { _, newValue in
            offsetX = newValue
        }
        .onScrollPhaseChange { oldPhase, newPhase in
            let action = SwipeRule.triggeredAction(
                userWasScrolling: oldPhase == .interacting || oldPhase == .decelerating,
                isIdle: newPhase == .idle,
                distance: distance,
                rowWidth: rowWidth
            )
            switch action {
            case .fullToggle: toggle()
            case .fullDelete: onDelete()
            default: break
            }
        }
        .sensoryFeedback(.impact(weight: .medium), trigger: isPastFullThreshold) { _, isPast in
            isPast
        }
        .accessibilityAction(named: Text(isDone ? "Rétablir" : "Terminer"), toggle)
        .accessibilityAction(named: "Supprimer", onDelete)
    }

    /// Valide (ou rétablit) puis ramène la carte.
    private func toggle() {
        onToggle()
        Task {
            try? await Task.sleep(for: .milliseconds(150))
            withAnimation(.snappy) { position.scrollTo(x: cardOffset) }
        }
    }

    /// Zone large comme la ligne ; le bouton y occupe la partie découverte,
    /// collé à la carte, et s'étire avec le balayage.
    private func actionZone(
        exposed: CGFloat,
        alignment: Alignment,
        color: Color,
        foreground: Color,
        systemImage: String,
        title: LocalizedStringKey,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: systemImage)
                    .font(.system(size: 18, weight: .bold))
                Text(title)
                    .font(.caption.weight(.semibold))
            }
            .foregroundStyle(foreground)
            .frame(width: SwipeRule.revealWidth)
            // Le bouton couvre toute la partie découverte ; l'icône reste contre la carte.
            .frame(width: max(exposed, 0), alignment: alignment)
            .frame(maxHeight: .infinity)
            .background(color, in: .rect(cornerRadius: 18))
            .clipShape(.rect(cornerRadius: 18))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .opacity(exposed > 1 ? 1 : 0)
        .frame(maxWidth: .infinity, alignment: alignment)
        .containerRelativeFrame(.horizontal)
        .accessibilityHidden(true)
    }
}

/// Arrêts de la ligne : carte, bouton révélé ou balayage complet, de chaque côté.
private nonisolated struct SwipeSnapBehavior: ScrollTargetBehavior {
    let rowWidth: CGFloat

    func updateTarget(_ target: inout ScrollTarget, context: TargetContext) {
        guard rowWidth > 0 else { return }
        let cardOffset = rowWidth + SwipeRule.spacing
        let stop = SwipeRule.stop(forDistance: target.rect.minX - cardOffset, rowWidth: rowWidth)
        target.rect.origin.x = cardOffset + SwipeRule.distance(for: stop, rowWidth: rowWidth)
    }
}
