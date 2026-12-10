//
//  TripCover.swift
//  Plates
//
//  Created by Trevor Piltch on 12/9/26.
//

import SwiftUI

/// Trip cover card: gradient, name, and a few details.
struct TripCover: View {
	let name: String
	let icon: String
	let color: Color
	let difficulty: Trip.Difficulty
	let isRealistic: Bool
	let createdAt: Date
	var height: CGFloat = 170

	init(name: String, icon: String, color: Color, difficulty: Trip.Difficulty, isRealistic: Bool, createdAt: Date, height: CGFloat = 170) {
		self.name = name
		self.icon = icon
		self.color = color
		self.difficulty = difficulty
		self.isRealistic = isRealistic
		self.createdAt = createdAt
		self.height = height
	}

	init(trip: Trip, height: CGFloat = 170) {
		self.init(
			name: trip.name,
			icon: trip.icon,
			color: trip.tint,
			difficulty: trip.difficulty,
			isRealistic: trip.isRealistic,
			createdAt: trip.createdAt,
			height: height
		)
	}

	var body: some View {
		ZStack(alignment: .bottomLeading) {
			LinearGradient(colors: [color.opacity(0.6), color], startPoint: .leading, endPoint: .trailing)

			Image(systemName: icon)
				.font(.system(size: 110))
				.foregroundStyle(.white.opacity(0.18))
				.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
				.padding(.top, 16)
				.offset(x: 24)

			VStack(alignment: .leading, spacing: 6) {
				HStack(spacing: 6) {
					Tag(text: difficulty.title, systemImage: difficulty.icon)
					
					if isRealistic {
						Tag(text: "Realistic", systemImage: "location.fill")
					}
				}
				Text(name)
					.font(.title.bold())
					.lineLimit(1)
				
				Text(createdAt, format: .dateTime.month(.abbreviated).day().year())
					.font(.subheadline)
					.foregroundStyle(.white.opacity(0.85))
			}
			.foregroundStyle(.white)
			.padding(20)
		}
		.frame(height: height)
		.clipShape(.rect(cornerRadius: 22))
		.accessibilityElement(children: .combine)
	}
}