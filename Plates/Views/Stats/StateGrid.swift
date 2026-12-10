//
//  StateGrid.swift
//  Plates
//

import SwiftUI

/// Every state as an icon, faded until it's been spotted.
struct StateGrid: View {
	let seenCodes: Set<String>

	private static let columns = [GridItem(.adaptive(minimum: 40), spacing: 8)]

	var body: some View {
		LazyVGrid(columns: Self.columns, spacing: 8) {
			ForEach(USState.all) { state in
				StateGridItem(state: state, isSeen: seenCodes.contains(state.code))
			}
		}
		.section()
	}
}

private struct StateGridItem: View {
	let state: USState
	let isSeen: Bool

	var body: some View {
		StateIcon(state: state, size: 40)
			.saturation(isSeen ? 1 : 0)
			.opacity(isSeen ? 1 : 0.3)
			.accessibilityLabel(state.name)
			.accessibilityValue(isSeen ? Text("Seen") : Text("Not seen"))
	}
}

#Preview {
	StateGrid(seenCodes: ["CA", "NY", "TX", "WA", "FL"])
		.padding()
}
