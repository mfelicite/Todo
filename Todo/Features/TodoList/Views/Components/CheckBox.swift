//
//  CheckBox.swift
//  Todo
//

import SwiftUI

/// Case à cocher arrondie, pleine et cochée quand `isOn` est vrai.
struct CheckBox: View {
    let isOn: Bool

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(Color.checkboxBorder, lineWidth: 2)
                .opacity(isOn ? 0 : 1)
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.accentColor)
                .opacity(isOn ? 1 : 0)
            Image(systemName: "checkmark")
                .font(.system(size: 13, weight: .heavy))
                .foregroundStyle(Color.onAccent)
                .scaleEffect(isOn ? 1 : 0.4)
                .opacity(isOn ? 1 : 0)
        }
        .frame(width: 26, height: 26)
        .accessibilityHidden(true)
    }
}

#Preview {
    HStack(spacing: 16) {
        CheckBox(isOn: false)
        CheckBox(isOn: true)
    }
    .padding()
}
