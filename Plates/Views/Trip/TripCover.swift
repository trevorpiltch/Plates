//
//  TripCover.swift
//  Plates
//
//  Created by Trevor Piltch on 12/9/26.
//


import SwiftData
import SwiftUI

/// Trip cover card: gradient, name, and a few details.
struct TripCover: View {
	let trip: Trip
	var height: CGFloat = 170

	private var color: Color { trip.tint }
	private var icon: String { trip.icon }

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
					Tag(text: trip.difficulty.title, systemImage: trip.difficulty.icon)
					
					if trip.isRealistic {
						Tag(text: "Realistic", systemImage: "location.fill")
					}
				}
				Text(trip.name)
					.font(.title.bold())
					.lineLimit(1)
				
				Text("\(trip.createdAt.formatted(date: .abbreviated, time: .omitted))")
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