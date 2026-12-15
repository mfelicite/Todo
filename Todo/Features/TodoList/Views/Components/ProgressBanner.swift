//
//  ProgressBanner.swift
//  Todo
//

import SwiftUI

/// Bandeau « 2 sur 5 terminées » avec sa barre de progression.
struct ProgressBanner: View {
    let done: Int
    let total: Int
    let progress: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("\(done) sur \(total)")
                    .font(.system(.title, design: .rounded, weight: .bold))
                    .foregroundStyle(Color.bannerText)
                Spacer()
                Text(done > 1 ? "terminées" : "terminée")
                    .font(.subheadline)
                    .foregroundStyle(Color.bannerMuted)
            }

            Capsule()
                .fill(Color.progressTrack)
                .frame(height: 8)
                .overlay(alignment: .leading) {
                    GeometryReader { proxy in
                        Capsule()
                            .fill(Color.accentColor)
                            .frame(width: proxy.size.width * progress)
                    }
                }
                .animation(.snappy, value: progress)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 18)
        .background(Color.banner, in: .rect(cornerRadius: 22))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(done) tâches terminées sur \(total)")
    }
}

#Preview {
    ProgressBanner(done: 2, total: 5, progress: 0.4)
        .padding()
}
