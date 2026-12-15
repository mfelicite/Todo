//
//  SwipeRule.swift
//  Todo
//

import CoreGraphics

/// Position où une ligne balayable s'arrête.
nonisolated enum SwipeStop: Equatable {
    /// La carte remplit la ligne.
    case card
    /// Balayage partiel vers la droite : le bouton Terminer attend un appui.
    case revealToggle
    /// Balayage complet vers la droite : la tâche est validée au relâché.
    case fullToggle
    /// Balayage partiel vers la gauche : le bouton Supprimer attend un appui.
    case revealDelete
    /// Balayage complet vers la gauche : la tâche est supprimée au relâché.
    case fullDelete
}

/// Règles du balayage, isolées de la vue pour être testées.
///
/// Les distances se mesurent depuis la position « carte » : négatives quand
/// on découvre l'action de gauche (Terminer), positives pour celle de droite
/// (Supprimer).
nonisolated enum SwipeRule {
    /// Largeur d'un bouton révélé par un balayage partiel.
    static let revealWidth: CGFloat = 92
    /// Écart entre la carte et le bouton.
    static let spacing: CGFloat = 10

    /// Où la ligne s'arrête pour une distance relâchée (élan compris).
    /// - moins de la moitié d'un bouton : retour à la carte ;
    /// - au-delà de la moitié de la ligne : balayage complet ;
    /// - entre les deux : bouton révélé.
    static func stop(forDistance distance: CGFloat, rowWidth: CGFloat) -> SwipeStop {
        let magnitude = abs(distance)
        if magnitude < (revealWidth + spacing) / 2 { return .card }
        if magnitude >= rowWidth / 2 { return distance < 0 ? .fullToggle : .fullDelete }
        return distance < 0 ? .revealToggle : .revealDelete
    }

    /// Distance depuis la carte à laquelle correspond un arrêt.
    static func distance(for stop: SwipeStop, rowWidth: CGFloat) -> CGFloat {
        switch stop {
        case .card: 0
        case .revealToggle: -(revealWidth + spacing)
        case .revealDelete: revealWidth + spacing
        case .fullToggle: -(rowWidth + spacing)
        case .fullDelete: rowWidth + spacing
        }
    }

    /// Le balayage complet atteint-il le seuil de déclenchement ?
    /// Sert au retour haptique pendant le geste.
    static func isPastFullThreshold(distance: CGFloat, rowWidth: CGFloat) -> Bool {
        rowWidth > 0 && abs(distance) >= rowWidth / 2
    }

    /// Action à déclencher quand la ligne s'immobilise, ou `nil`.
    /// Seul un balayage complet fait par l'utilisateur déclenche quelque chose :
    /// une ligne qui apparaît (nouvelle tâche) peut se poser n'importe où
    /// sans geste et ne doit rien déclencher.
    static func triggeredAction(
        userWasScrolling: Bool,
        isIdle: Bool,
        distance: CGFloat,
        rowWidth: CGFloat
    ) -> SwipeStop? {
        guard userWasScrolling, isIdle, rowWidth > 0 else { return nil }
        let stop = stop(forDistance: distance, rowWidth: rowWidth)
        return stop == .fullToggle || stop == .fullDelete ? stop : nil
    }
}
