//
//  Tag.swift
//  Plates
//
//  Created by Trevor Piltch on 12/9/26.
//


import SwiftData
import SwiftUI

struct Tag: View {
	let text: String
	let systemImage: String

	var body: some View {
		HStack(spacing: 4) {
			Image(systemName: systemImage)
			Text(text)
		}
		.font(.caption.weight(.semibold))
		.padding(.horizontal, 8)
		.padding(.vertical, 4)
		.background(.white.opacity(0.22), in: .capsule)
	}
}
