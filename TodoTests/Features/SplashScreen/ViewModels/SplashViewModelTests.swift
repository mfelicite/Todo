//
//  SplashViewModelTests.swift
//  TodoTests
//

import Testing
@testable import Todo

@MainActor
struct SplashViewModelTests {

    @Test func startsVisibleInLaunchPhase() {
        let viewModel = SplashViewModel()
        #expect(viewModel.phase == .launch)
        #expect(viewModel.isVisible)
        #expect(!viewModel.isLeaving)
    }

    @Test func startBeginsLeaving() {
        let viewModel = SplashViewModel()
        viewModel.start()
        #expect(viewModel.phase == .leaving)
        #expect(viewModel.isLeaving)
        #expect(viewModel.isVisible)
    }

    @Test func finishAfterStartHidesSplash() {
        let viewModel = SplashViewModel()
        viewModel.start()
        viewModel.finish()
        #expect(viewModel.phase == .finished)
        #expect(!viewModel.isVisible)
    }

    @Test func finishBeforeStartIsIgnored() {
        let viewModel = SplashViewModel()
        viewModel.finish()
        #expect(viewModel.phase == .launch)
    }

    @Test func startAfterFinishDoesNotReplay() {
        let viewModel = SplashViewModel()
        viewModel.start()
        viewModel.finish()
        viewModel.start()
        #expect(viewModel.phase == .finished)
    }

    @Test func exitStaysUnderOneSecond() {
        #expect(SplashViewModel.exitDuration < 1)
    }
}
