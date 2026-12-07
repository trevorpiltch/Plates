//
//  SplashView.swift
//  Plates
//

import SwiftUI

/// Brief branded intro shown on launch. Picks up from the solid-green launch screen.
struct SplashView: View {
	let onFinish: () -> Void

	@State private var appeared = false
	@State private var bounce = false
	@State private var finished = false

	var body: some View {
		ZStack {
			Color.splashGreen.ignoresSafeArea()

			VStack(spacing: 14) {
				Image(systemName: "licenseplate.fill")
					.font(.system(size: 96))
					.symbolEffect(.bounce, value: bounce)
				Text("Plates")
					.font(.system(.largeTitle, design: .rounded).weight(.bold))
				Text("License plate bingo for the road")
					.font(.headline)
					.foregroundStyle(.white.opacity(0.75))
			}
			.foregroundStyle(.white)
			.scaleEffect(appeared ? 1 : 0.85)
			.opacity(appeared ? 1 : 0)
		}
		.contentShape(.rect)
		.onTapGesture(perform: finish)
		.task {
			withAnimation(.spring(duration: 0.6, bounce: 0.3)) { appeared = true }
			try? await Task.sleep(for: .seconds(0.5))
			bounce.toggle()
			try? await Task.sleep(for: .seconds(1.2))
			finish()
		}
		.accessibilityElement(children: .combine)
	}

	private func finish() {
		guard !finished else { return }
		finished = true
		onFinish()
	}
}

#Preview {
	SplashView {}
}
