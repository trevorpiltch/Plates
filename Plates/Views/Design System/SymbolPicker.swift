//
//  SymbolPicker.swift
//  Plates
//

import SwiftUI

/// A searchable grid of SF Symbols, grouped by category.
struct SymbolPicker: View {
	@Binding var selection: String
	var color: Color = .accentColor

	@Environment(\.dismiss) private var dismiss
	@State private var query = ""

	private let columns = [GridItem(.adaptive(minimum: 52), spacing: 12)]

	private var sections: [SymbolCategory] {
		let trimmed = query.trimmingCharacters(in: .whitespaces).lowercased()
		guard !trimmed.isEmpty else { return SymbolCategory.all }
		return SymbolCategory.all.compactMap { category in
			let matches = category.symbols.filter { $0.contains(trimmed) }
			return matches.isEmpty ? nil : SymbolCategory(name: category.name, symbols: matches)
		}
	}

	var body: some View {
		NavigationStack {
			ScrollView {
				LazyVGrid(columns: columns, alignment: .leading, spacing: 12, pinnedViews: .sectionHeaders) {
					ForEach(sections) { category in
						Section {
							ForEach(category.symbols, id: \.self) { symbol in
								cell(for: symbol)
							}
						} header: {
							Text(category.name.uppercased())
								.font(.subheadline)
								.foregroundStyle(Color.secondary)
								.frame(maxWidth: .infinity, alignment: .leading)
								.padding(.vertical, 6)
						}
					}
				}
				.padding(.horizontal)

				if sections.isEmpty {
					ContentUnavailableView.search(text: query)
						.padding(.top, 40)
				}
			}
			.searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search symbols")
			.navigationTitle("Icon")
			.navigationBarTitleDisplayMode(.inline)
			.toolbar {
				ToolbarItem(placement: .cancellationAction) {
					Button("Cancel", systemImage: "xmark") { dismiss() }
				}
			}
		}
	}

	private func cell(for symbol: String) -> some View {
		let isSelected = symbol == selection
		return Button {
			selection = symbol
			dismiss()
		} label: {
			Image(systemName: symbol)
				.font(.title2)
				.frame(width: 52, height: 52)
				.foregroundStyle(isSelected ? Color.white : Color.primary)
				.background(isSelected ? color : Color(uiColor: .tertiarySystemFill), in: .rect(cornerRadius: 12))
		}
		.buttonStyle(.plain)
		.accessibilityLabel(symbol.replacingOccurrences(of: ".", with: " "))
		.accessibilityAddTraits(isSelected ? .isSelected : [])
	}
}

struct SymbolCategory: Identifiable {
	let name: String
	let symbols: [String]

	var id: String { name }

	/// Curated symbols. Any name the running OS doesn't know is dropped so the grid never shows blanks.
	static let all: [SymbolCategory] = [
		SymbolCategory(name: "Transportation", symbols: [
			"car.fill", "car.side.fill", "car.2.fill", "suv.side.fill", "truck.pickup.side.fill",
			"bus.fill", "bus.doubledecker.fill", "tram.fill", "cablecar.fill", "train.side.front.car",
			"bicycle", "scooter", "motorcycle", "sailboat.fill", "ferry.fill", "airplane",
			"airplane.departure", "fuelpump.fill", "ev.charger.fill", "steeringwheel", "road.lanes",
		]),
		SymbolCategory(name: "Places", symbols: [
			"map.fill", "mappin.and.ellipse", "location.fill", "signpost.right.fill", "house.fill",
			"building.2.fill", "building.columns.fill", "tent.fill", "tent.2.fill", "flag.fill",
			"flag.checkered", "globe.americas.fill", "binoculars.fill", "camera.fill", "suitcase.fill",
			"suitcase.rolling.fill", "bed.double.fill", "fork.knife", "cup.and.saucer.fill", "cart.fill",
		]),
		SymbolCategory(name: "Nature", symbols: [
			"sun.max.fill", "sunrise.fill", "sunset.fill", "moon.stars.fill", "cloud.sun.fill",
			"cloud.rain.fill", "snowflake", "wind", "mountain.2.fill", "tree.fill", "leaf.fill",
			"camera.macro", "water.waves", "drop.fill", "flame.fill", "beach.umbrella.fill",
			"fish.fill", "bird.fill", "pawprint.fill", "tortoise.fill", "hare.fill", "ladybug.fill",
		]),
		SymbolCategory(name: "Activities", symbols: [
			"figure.hiking", "figure.walk", "figure.run", "figure.open.water.swim", "figure.skiing.downhill",
			"figure.surfing", "figure.fishing", "figure.climbing", "figure.camping", "sportscourt.fill",
			"soccerball", "baseball.fill", "basketball.fill", "football.fill", "tennis.racket",
			"gamecontroller.fill", "music.note", "headphones", "theatermasks.fill", "ticket.fill",
		]),
		SymbolCategory(name: "Objects", symbols: [
			"star.fill", "heart.fill", "bolt.fill", "sparkles", "crown.fill", "trophy.fill",
			"medal.fill", "gift.fill", "balloon.2.fill", "party.popper.fill", "birthday.cake.fill",
			"backpack.fill", "book.fill", "bookmark.fill", "tag.fill", "key.fill", "lightbulb.fill",
			"puzzlepiece.fill", "dice.fill", "paintpalette.fill", "graduationcap.fill", "briefcase.fill",
		]),
		SymbolCategory(name: "People", symbols: [
			"person.fill", "person.2.fill", "person.3.fill", "figure.2.and.child.holdinghands",
			"figure.and.child.holdinghands", "face.smiling.fill", "hand.wave.fill", "hand.thumbsup.fill",
			"dog.fill", "cat.fill",
		]),
		SymbolCategory(name: "Shapes", symbols: [
			"circle.fill", "square.fill", "triangle.fill", "diamond.fill", "hexagon.fill",
			"seal.fill", "shield.fill", "capsule.fill", "rhombus.fill", "pentagon.fill",
		]),
	].map { category in
		SymbolCategory(name: category.name, symbols: category.symbols.filter { UIImage(systemName: $0) != nil })
	}
}

#Preview {
	@Previewable @State var symbol = "car.fill"
	SymbolPicker(selection: $symbol, color: .green)
}
