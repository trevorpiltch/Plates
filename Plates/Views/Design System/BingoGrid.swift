//
//  BingoGrid.swift
//  Plates
//
//  Created by Trevor Piltch on 12/7/26.
//


import SwiftUI

struct BingoGrid: View {
	let trip: Trip
	let onTap: (Int) -> Void

	private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: Trip.size)

	var body: some View {
		let winners = trip.winningIndices
		LazyVGrid(columns: columns, spacing: 8) {
			ForEach(Array(trip.cells.enumerated()), id: \.element.id) { index, cell in
				Button {
					onTap(index)
				} label: {
					BingoTile(cell: cell, isRealistic: trip.isRealistic, isWinning: winners.contains(index))
				}
				.buttonStyle(.plain)
				.allowsHitTesting(!cell.isFree)
				.accessibilityLabel(cell.isFree ? "\(cell.displayName), free space" : cell.displayName)
				.accessibilityValue(cell.isMarked ? "Spotted" : "Not spotted")
				.accessibilityAddTraits(cell.isMarked ? .isSelected : [])
			}
		}
	}
}

struct BingoTile: View {
	let cell: BingoCell
	let isRealistic: Bool
	let isWinning: Bool

	private var tint: Color { cell.isFree ? .platesGreen : (cell.state?.tint ?? .gray) }

	var body: some View {
		VStack(spacing: 2) {
			Text(cell.code)
				.font(.system(.title3, design: .rounded).weight(.bold))
				.fixedSize()
			if cell.isFree {
				HStack(spacing: 2) {
					Image(systemName: isRealistic ? "location.fill" : "house.fill")
					Text(isRealistic ? "Here" : "Home")
				}
				.font(.system(size: 9, weight: .semibold))
				.fixedSize()
			} else {
				Text(cell.displayName)
					.font(.system(size: 9, weight: .medium))
					.lineLimit(1)
					.minimumScaleFactor(0.6)
			}
		}
		.padding(.horizontal, 3)
		.foregroundStyle(cell.isMarked ? .white : tint)
		.frame(maxWidth: .infinity)
		.frame(height: 62)
		.background(
			cell.isMarked ? AnyShapeStyle(tint.gradient) : AnyShapeStyle(tint.opacity(0.12)),
			in: .rect(cornerRadius: 12)
		)
		.overlay(alignment: .topTrailing) {
			if cell.foundAt != nil {
				Image(systemName: "checkmark.circle.fill")
					.font(.caption)
					.foregroundStyle(.white)
					.padding(4)
					.transition(.scale.combined(with: .opacity))
			}
		}
		.overlay {
			RoundedRectangle(cornerRadius: 12)
				.strokeBorder(.yellow, lineWidth: isWinning ? 3 : 0)
		}
		.contentShape(.rect(cornerRadius: 12))
	}
}

