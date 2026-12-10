//
//  StatesSeenCard.swift
//  Plates
//

import SwiftUI

/// "23 of 51" states seen, with a progress bar.
struct StatesSeenCard: View {
	let seenCount: Int
	let totalCount: Int

	var body: some View {
		VStack(alignment: .leading, spacing: 10) {
			Text("States Seen")
				.font(.subheadline.weight(.semibold))
				.foregroundStyle(.secondary)

			HStack(alignment: .firstTextBaseline, spacing: 6) {
				Text(seenCount, format: .number)
					.font(.system(size: 56, weight: .bold, design: .rounded))
					.contentTransition(.numericText())

				Text("of \(totalCount)", comment: "Follows the number of states seen, e.g. \"of 51\".")
					.font(.title3.weight(.semibold))
					.foregroundStyle(.secondary)
			}

			ProgressView(value: Double(seenCount), total: Double(totalCount))
				.tint(.platesGreen)
		}
		.frame(maxWidth: .infinity, alignment: .leading)
		.section()
		.accessibilityElement(children: .ignore)
		.accessibilityLabel("States seen")
		.accessibilityValue(Text("\(seenCount) of \(totalCount)", comment: "Accessibility value: states seen out of the total."))
	}
}

#Preview {
	StatesSeenCard(seenCount: 23, totalCount: 51)
		.padding()
}
