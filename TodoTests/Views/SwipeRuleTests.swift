//
//  SwipeRuleTests.swift
//  TodoTests
//

import CoreGraphics
import Testing
@testable import Todo

struct SwipeRuleTests {
    let width: CGFloat = 358

    @Test("Les arrêts selon la distance relâchée", arguments: [
        (CGFloat(0), SwipeStop.card),
        (-40, .card),
        (40, .card),
        (-60, .revealToggle),
        (-150, .revealToggle),
        (60, .revealDelete),
        (150, .revealDelete),
        (-179, .fullToggle),
        (-368, .fullToggle),
        (179, .fullDelete),
        (368, .fullDelete),
    ])
    func stops(distance: CGFloat, expected: SwipeStop) {
        #expect(SwipeRule.stop(forDistance: distance, rowWidth: width) == expected)
    }

    @Test("Chaque arrêt retombe sur lui-même")
    func stopDistancesAreStable() {
        for stop in [SwipeStop.card, .revealToggle, .fullToggle, .revealDelete, .fullDelete] {
            let distance = SwipeRule.distance(for: stop, rowWidth: width)
            #expect(SwipeRule.stop(forDistance: distance, rowWidth: width) == stop)
        }
    }

    @Test("Un balayage complet relâché déclenche l'action")
    func fullSwipeTriggers() {
        #expect(SwipeRule.triggeredAction(
            userWasScrolling: true, isIdle: true, distance: -(width + 10), rowWidth: width
        ) == .fullToggle)
        #expect(SwipeRule.triggeredAction(
            userWasScrolling: true, isIdle: true, distance: width + 10, rowWidth: width
        ) == .fullDelete)
    }

    @Test("Un bouton révélé attend un appui", arguments: [CGFloat(-102), 102])
    func revealDoesNotTrigger(distance: CGFloat) {
        #expect(SwipeRule.triggeredAction(
            userWasScrolling: true, isIdle: true, distance: distance, rowWidth: width
        ) == nil)
    }

    @Test("Une ligne qui apparaît sans geste ne déclenche rien")
    func newRowDoesNotTrigger() {
        // Régression : une nouvelle tâche apparaissait comme faite.
        #expect(SwipeRule.triggeredAction(
            userWasScrolling: false, isIdle: true, distance: -(width + 10), rowWidth: width
        ) == nil)
    }

    @Test("Rien ne se déclenche tant que la ligne bouge ou n'est pas mesurée")
    func movingOrUnmeasuredRowDoesNotTrigger() {
        #expect(SwipeRule.triggeredAction(
            userWasScrolling: true, isIdle: false, distance: -(width + 10), rowWidth: width
        ) == nil)
        #expect(SwipeRule.triggeredAction(
            userWasScrolling: true, isIdle: true, distance: -10, rowWidth: 0
        ) == nil)
    }
}
