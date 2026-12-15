//
//  SplashViewModel.swift
//  Todo
//

import Foundation
import Observation

/// État du splash affiché juste après l'écran de lancement natif.
///
/// Le splash reprend exactement l'écran de lancement (fond crème, coche au centre),
/// puis s'efface en une seule animation pour révéler la liste. Aucune attente
/// artificielle : la durée totale est celle de l'animation de sortie.
@Observable
final class SplashViewModel {
    enum Phase: Equatable {
        /// Identique à l'écran de lancement natif.
        case launch
        /// Animation de sortie en cours.
        case leaving
        /// Splash retiré de la hiérarchie.
        case finished
    }

    /// Durée de l'animation de sortie, en secondes.
    nonisolated static let exitDuration: TimeInterval = 0.45

    private(set) var phase: Phase = .launch

    var isVisible: Bool { phase != .finished }
    var isLeaving: Bool { phase == .leaving }

    /// Démarre la sortie. Sans effet si elle a déjà commencé.
    func start() {
        guard phase == .launch else { return }
        phase = .leaving
    }

    /// À appeler quand l'animation de sortie est terminée.
    func finish() {
        guard phase == .leaving else { return }
        phase = .finished
    }
}
