//
//  SwipeToggleRuleTests.swift
//  TodoTests
//

import CoreGraphics
import Testing
@testable import Todo

struct SwipeToggleRuleTests {
    let cardOffset: CGFloat = 102

    @Test("Une ligne qui apparaît sans geste ne valide pas la tâche")
    func newRowDoesNotToggle() {
        // Régression : une nouvelle tâche apparaissait comme faite.
        #expect(SwipeToggleRule.shouldToggle(
            userWasScrolling: false, isIdle: true, offset: 0, cardOffset: cardOffset
        ) == false)
    }

    @Test("Un balayage relâché sur l'action de gauche valide la tâche")
    func swipeToLeadingActionToggles() {
        #expect(SwipeToggleRule.shouldToggle(
            userWasScrolling: true, isIdle: true, offset: 0, cardOffset: cardOffset
        ))
    }

    @Test("Un balayage relâché avant la moitié ne valide pas", arguments: [
        CGFloat(51), 102, 204,
    ])
    func shortSwipeDoesNotToggle(offset: CGFloat) {
        #expect(SwipeToggleRule.shouldToggle(
            userWasScrolling: true, isIdle: true, offset: offset, cardOffset: cardOffset
        ) == false)
    }

    @Test("Rien ne se passe tant que la ligne bouge")
    func movingRowDoesNotToggle() {
        #expect(SwipeToggleRule.shouldToggle(
            userWasScrolling: true, isIdle: false, offset: 0, cardOffset: cardOffset
        ) == false)
    }
}
