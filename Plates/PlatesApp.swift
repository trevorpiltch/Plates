//
//  PlatesApp.swift
//  Plates
//
//  Created by Trevor Piltch on 6/14/21.
//

import SwiftData
import SwiftUI

@main
struct PlatesApp: App {
	var body: some Scene {
		WindowGroup {
			RootView()
		}
		.modelContainer(for: Trip.self)
	}
}

struct RootView: View {
	@AppStorage("homeState") private var homeStateCode = ""
	@AppStorage("showOnboarding") private var showOnboarding = true

	var body: some View {
		TabView {
			Tab("Trips", systemImage: "car.side") {
				TripsView()
			}
			
			Tab("Stats", systemImage: "square.grid.3x3") {
				StatsView()
			}
		}
		.tint(.platesGreen)
		.sheet(isPresented: $showOnboarding) {
			OnboardingView(homeStateCode: $homeStateCode) {
				showOnboarding = false
			}
			.interactiveDismissDisabled()
		}
	}
}
