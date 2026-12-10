//
//  SectionHeader.swift
//  Plates
//

import SwiftUI

/// The small, secondary caption above a `.section()` card, e.g. "TRIP DETAILS".
struct SectionHeader: View {
	let title: LocalizedStringKey

	init(_ title: LocalizedStringKey) {
		self.title = title
	}

	var body: some View {
		Text(title)
			.font(.subheadline)
			.foregroundStyle(.secondary)
			.padding(.top)
	}
}

#Preview {
	SectionHeader("TRIP DETAILS")
}
