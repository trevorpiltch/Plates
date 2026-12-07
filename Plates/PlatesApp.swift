//
//  PlatesApp.swift
//  Plates
//
//  Created by Trevor Piltch on 6/14/21.
//

import SwiftUI

@main
struct PlatesApp: App {
	var body: some Scene {
		WindowGroup {
			RootView()
		}
	}
}

/// Splash, then the trips list. Onboarding appears over it until a home state is chosen.
struct RootView: View {
	@AppStorage("homeState") private var homeStateCode = ""
	@State private var showSplash = true
	@State private var showOnboarding = false
	@State private var store = TripStore()

	var body: some View {
		if showSplash {
			SplashView {
				withAnimation(.easeInOut(duration: 0.4)) { showSplash = false }
				if homeStateCode.isEmpty {
					Task {
						try? await Task.sleep(for: .seconds(0.5))
						showOnboarding = true
					}
				}
			}
			.transition(.opacity)
		} else {
			TripsView(store: store)
				.tint(.platesGreen)
				.transition(.opacity)
				.sheet(isPresented: $showOnboarding) {
					OnboardingView(homeStateCode: $homeStateCode) { showOnboarding = false }
						.interactiveDismissDisabled()
				}
		}
	}
}
