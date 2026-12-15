//
//  SwipeToggleRule.swift
//  Todo
//

import CoreGraphics

/// Décide si un balayage vers la droite doit valider la tâche.
/// Isolée de la vue pour être testée : une ligne qui vient d'apparaître
/// (nouvelle tâche) peut passer au repos avec un décalage de 0 sans que
/// l'utilisateur ait touché quoi que ce soit, et ne doit rien valider.
enum SwipeToggleRule {
    static func shouldToggle(
        userWasScrolling: Bool,
        isIdle: Bool,
        offset: CGFloat,
        cardOffset: CGFloat
    ) -> Bool {
        userWasScrolling && isIdle && offset < cardOffset / 2
    }
}
