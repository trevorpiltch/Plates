//
//  SectionModifier.swift
//  Plates
//
//  Created by Trevor Piltch on 12/6/26.
//

import Foundation
import SwiftUI

extension View {
	func section() -> some View {
		modifier(SectionModifier())
	}
	
	func sectionTitle() -> some View {
		modifier(SectionTitle())
	}
}

private struct SectionModifier: ViewModifier {
	func body(content: Content) -> some View {
		content
			.padding()
			.frame(maxWidth: .infinity)
			.background(Color(uiColor: .tertiarySystemFill))
			.clipShape(RoundedRectangle(cornerRadius: 32))
	}
}

private struct SectionTitle: ViewModifier {
	func body(content: Content) -> some View {
		content
			.font(.title3)
	}
}
