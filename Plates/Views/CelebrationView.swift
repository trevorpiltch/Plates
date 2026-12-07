//
//  CelebrationView.swift
//  Plates
//

import SwiftUI

/// Half-height sheet shown when a line or the whole card is completed.
struct CelebrationView: View {
	let celebration: Celebration

	@Environment(\.dismiss) private var dismiss
	@State private var bounce = false

	var body: some View {
		VStack(spacing: 14) {
			Image(systemName: celebration == .blackout ? "star.circle.fill" : "trophy.fill")
				.font(.system(size: 72))
				.foregroundStyle(.yellow.gradient)
				.symbolEffect(.bounce, options: .repeat(2), value: bounce)
				.padding(.top, 8)

			Text(celebration == .blackout ? "Blackout!" : "Bingo!")
				.font(.largeTitle.bold())

			Text(subtitle)
				.foregroundStyle(.secondary)
				.multilineTextAlignment(.center)

			Spacer(minLength: 0)

			Button {
				dismiss()
			} label: {
				Text("Keep Spotting")
					.font(.headline)
					.frame(maxWidth: .infinity)
			}
			.buttonStyle(.borderedProminent)
			.controlSize(.large)
		}
		.padding(28)
		.presentationDetents([.medium])
		.onAppear { bounce.toggle() }
	}

	private var subtitle: String {
		switch celebration {
		case .blackout: "Every plate on the card. Legendary road trip."
		case .bingo(1): "Five in a row! Keep going for more lines."
		case .bingo(let n): "That's \(n) bingos on this card."
		}
	}
}

#Preview {
	Text("Card").sheet(isPresented: .constant(true)) {
		CelebrationView(celebration: .bingo(lines: 1))
	}
}
