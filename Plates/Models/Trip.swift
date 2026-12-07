//
//  Trip.swift
//  Plates
//

import Foundation
import SwiftUI

struct BingoCell: Codable, Hashable, Identifiable {
	let code: String
	/// The center square: the home state, or the state you're in for realistic trips.
	var isFree = false
	var foundAt: Date?

	var id: String { code }
	var isMarked: Bool { isFree || foundAt != nil }
	var state: USState? { USState.byCode[code] }
	var displayName: String { state?.name ?? code }
}

enum Difficulty: String, Codable, CaseIterable, Identifiable {
	case easy, medium, hard

	var id: Self { self }
	var title: String { rawValue.capitalized }

	var detail: String {
		switch self {
		case .easy: "Mostly nearby states you're likely to see."
		case .medium: "A mix of neighbors and states from farther away."
		case .hard: "Skips the closest neighbors and reaches across the country."
		}
	}
	
	var icon: String {
		switch self {
		case .easy:
			"01.circle"
		case .medium:
			"02.circle"
		case .hard:
			"03.circle"
		}
	}
	
	var color: Color {
		switch self {
		case .easy:
			return .green
		case .medium:
			return .orange
		case .hard:
			return .red
		}
	}
}

enum Celebration: Equatable, Identifiable {
	case bingo(lines: Int)
	case blackout

	var id: String {
		switch self {
		case .bingo(let n): "bingo-\(n)"
		case .blackout: "blackout"
		}
	}
}

struct Trip: Codable, Identifiable, Hashable {
	static let size = 5
	static let centerIndex = (size * size) / 2

	/// Every way to win: 5 rows, 5 columns, 2 diagonals.
	static let lines: [[Int]] = {
		let n = size
		let rows = (0..<n).map { r in (0..<n).map { r * n + $0 } }
		let cols = (0..<n).map { c in (0..<n).map { $0 * n + c } }
		let diagonals = [(0..<n).map { $0 * n + $0 }, (0..<n).map { $0 * n + (n - 1 - $0) }]
		return rows + cols + diagonals
	}()

	let id: UUID
	var name: String
	var difficulty: Difficulty
	var isRealistic: Bool
	var centerCode: String
	var colorIndex: Int
	/// SF Symbol shown on the trip's cover.
	var icon: String
	/// Cover color, stored as resolved RGBA so it can be saved.
	var color: Color.Resolved
	var createdAt: Date
	var cells: [BingoCell]
	var celebratedLines = 0

	static let defaultIcon = "car.fill"
	static let defaultColor = Color.Resolved(red: 0, green: 0.48, blue: 1)

	init(
		name: String,
		difficulty: Difficulty,
		isRealistic: Bool,
		center: USState,
		colorIndex: Int,
		icon: String = Trip.defaultIcon,
		color: Color.Resolved = Trip.defaultColor
	) {
		self.id = UUID()
		self.name = name
		self.difficulty = difficulty
		self.isRealistic = isRealistic
		self.centerCode = center.code
		self.colorIndex = colorIndex
		self.icon = icon
		self.color = color
		self.createdAt = .now
		self.cells = Self.deal(center: center, difficulty: difficulty, realistic: isRealistic)
	}

	var center: USState? { USState.byCode[centerCode] }
	var tint: Color { Color(color) }

	// MARK: Derived state

	var completedLines: [[Int]] {
		Self.lines.filter { line in line.allSatisfy { cells[$0].isMarked } }
	}

	var winningIndices: Set<Int> { Set(completedLines.flatMap { $0 }) }
	var spottedCount: Int { cells.filter { $0.foundAt != nil }.count }
	var totalPlates: Int { cells.count - 1 }
	var isBlackout: Bool { cells.allSatisfy(\.isMarked) }

	// MARK: Actions

	/// Marks or unmarks a plate, returning a celebration if it completed something new.
	mutating func toggle(at index: Int) -> Celebration? {
		guard cells.indices.contains(index), !cells[index].isFree else { return nil }
		let marking = cells[index].foundAt == nil
		cells[index].foundAt = marking ? .now : nil

		let lineCount = completedLines.count
		defer { celebratedLines = lineCount }
		if marking && isBlackout { return .blackout }
		if marking && lineCount > celebratedLines { return .bingo(lines: lineCount) }
		return nil
	}

	mutating func redeal() {
		guard let center else { return }
		cells = Self.deal(center: center, difficulty: difficulty, realistic: isRealistic)
		celebratedLines = 0
	}

	// MARK: Dealing

	/// How many steps a grid position is from the center square (1 = inner ring, 2 = outer ring).
	static func ring(of index: Int) -> Int {
		max(abs(index / size - 2), abs(index % size - 2))
	}

	/// Picks 24 states based on distance from the center state.
	/// Realistic cards place nearer states on the inner ring and farther ones on the outer ring.
	static func deal(center: USState, difficulty: Difficulty, realistic: Bool) -> [BingoCell] {
		let byDistance = USState.all
			.filter { $0 != center }
			.sorted { center.distance(to: $0) < center.distance(to: $1) }

		let pool: [USState] = switch difficulty {
		case .easy: Array(byDistance.prefix(28))
		case .medium: Array(byDistance.prefix(42))
		case .hard: Array(byDistance.dropFirst(8))
		}

		var picks = Array(pool.shuffled().prefix(size * size - 1))
		let positions = (0..<size * size).filter { $0 != centerIndex }
		let order: [Int]
		if realistic {
			picks.sort { center.distance(to: $0) < center.distance(to: $1) }
			order = positions.filter { ring(of: $0) == 1 }.shuffled() + positions.filter { ring(of: $0) == 2 }.shuffled()
		} else {
			order = positions.shuffled()
		}

		var grid = [BingoCell?](repeating: nil, count: size * size)
		grid[centerIndex] = BingoCell(code: center.code, isFree: true)
		for (position, state) in zip(order, picks) {
			grid[position] = BingoCell(code: state.code)
		}
		return grid.compactMap { $0 }
	}
}

// MARK: Codable

extension Trip {
	private enum CodingKeys: String, CodingKey {
		case id, name, difficulty, isRealistic, centerCode, colorIndex, icon, color, createdAt, cells, celebratedLines
	}

	/// Trips saved before icon and color existed fall back to the defaults.
	init(from decoder: Decoder) throws {
		let c = try decoder.container(keyedBy: CodingKeys.self)
		id = try c.decode(UUID.self, forKey: .id)
		name = try c.decode(String.self, forKey: .name)
		difficulty = try c.decode(Difficulty.self, forKey: .difficulty)
		isRealistic = try c.decode(Bool.self, forKey: .isRealistic)
		centerCode = try c.decode(String.self, forKey: .centerCode)
		colorIndex = try c.decode(Int.self, forKey: .colorIndex)
		icon = try c.decodeIfPresent(String.self, forKey: .icon) ?? Trip.defaultIcon
		color = try c.decodeIfPresent(Color.Resolved.self, forKey: .color) ?? Trip.defaultColor
		createdAt = try c.decode(Date.self, forKey: .createdAt)
		cells = try c.decode([BingoCell].self, forKey: .cells)
		celebratedLines = try c.decodeIfPresent(Int.self, forKey: .celebratedLines) ?? 0
	}
}
