//
//  SplashView.swift
//  Todo
//

import SwiftUI

/// Prend le relais de l'écran de lancement natif (même fond, même image, même
/// position) puis s'efface : la coche grossit en disparaissant et le fond crème
/// devient transparent, ce qui révèle la liste placée dessous.
struct SplashView: View {
    let viewModel: SplashViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            Color.paper
            Image(.launchLogo)
                .scaleEffect(logoScale)
        }
        .opacity(viewModel.isLeaving ? 0 : 1)
        // L'écran de lancement centre l'image sur tout l'écran, sans marges de sécurité.
        .ignoresSafeArea()
        .accessibilityHidden(true)
        .allowsHitTesting(!viewModel.isLeaving)
        .onAppear {
            withAnimation(.easeIn(duration: SplashViewModel.exitDuration)) {
                viewModel.start()
            } completion: {
                viewModel.finish()
            }
        }
    }

    private var logoScale: CGFloat {
        guard viewModel.isLeaving, !reduceMotion else { return 1 }
        return 1.6
    }
}

#Preview {
    SplashView(viewModel: SplashViewModel())
}
