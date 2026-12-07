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

struct RootView: View {
	@AppStorage("homeState") private var homeStateCode = ""
	@AppStorage("showOnboarding") private var showOnboarding = true
	
	@State private var store = TripStore()

	var body: some View {
		TripsView(store: store)
			.tint(.platesGreen)
			.sheet(isPresented: $showOnboarding) {
				OnboardingView(homeStateCode: $homeStateCode) {
					showOnboarding = false
				}
				.interactiveDismissDisabled()
			}
	}
}
