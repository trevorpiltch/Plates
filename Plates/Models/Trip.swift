//
//  Trip.swift
//  Plates
//

import Foundation
import SwiftData
import SwiftUI

@Model
final class Trip {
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

	static let defaultIcon = "car.fill"
	static let defaultColor = Color.Resolved(red: 0, green: 0.48, blue: 1)

	@Attribute(.unique) var id: UUID
	var name: String
	var difficulty: Difficulty
	var isRealistic: Bool
	var centerCode: String
	/// SF Symbol shown on the trip's cover.
	var icon: String
	/// Cover color, stored as RGBA components so it can be saved.
	var colorRed: Double
	var colorGreen: Double
	var colorBlue: Double
	var colorOpacity: Double
	var createdAt: Date
	var cells: [BingoCell]
	var celebratedLines: Int
	var isActive = true

	init(
		id: UUID = UUID(),
		name: String,
		difficulty: Difficulty,
		isRealistic: Bool,
		centerCode: String,
		icon: String = Trip.defaultIcon,
		color: Color.Resolved = Trip.defaultColor,
		createdAt: Date = .now,
		cells: [BingoCell],
		celebratedLines: Int = 0
	) {
		self.id = id
		self.name = name
		self.difficulty = difficulty
		self.isRealistic = isRealistic
		self.centerCode = centerCode
		self.icon = icon
		self.colorRed = Double(color.red)
		self.colorGreen = Double(color.green)
		self.colorBlue = Double(color.blue)
		self.colorOpacity = Double(color.opacity)
		self.createdAt = createdAt
		self.cells = cells
		self.celebratedLines = celebratedLines
	}

	/// Deals a fresh card around `center`.
	convenience init(
		name: String,
		difficulty: Difficulty,
		isRealistic: Bool,
		center: USState,
		icon: String = Trip.defaultIcon,
		color: Color.Resolved = Trip.defaultColor
	) {
		self.init(
			name: name,
			difficulty: difficulty,
			isRealistic: isRealistic,
			centerCode: center.code,
			icon: icon,
			color: color,
			cells: Self.deal(center: center, difficulty: difficulty, realistic: isRealistic)
		)
	}

	var center: USState? { USState.byCode[centerCode] }

	var color: Color.Resolved {
		get {
			Color.Resolved(red: Float(colorRed), green: Float(colorGreen), blue: Float(colorBlue), opacity: Float(colorOpacity))
		}
		set {
			colorRed = Double(newValue.red)
			colorGreen = Double(newValue.green)
			colorBlue = Double(newValue.blue)
			colorOpacity = Double(newValue.opacity)
		}
	}

	// MARK: - Derived state

	var completedLines: [[Int]] {
		Self.lines.filter { line in line.allSatisfy { cells[$0].isMarked } }
	}

	var winningIndices: Set<Int> { Set(completedLines.flatMap { $0 }) }
	var spottedCount: Int { cells.count { $0.foundAt != nil } }
	var isBlackout: Bool { cells.allSatisfy(\.isMarked) }

	// MARK: - Actions

	/// Marks or unmarks a plate, returning a celebration if it completed something new.
	/// Archived trips are read-only, so this does nothing until the trip is reactivated.
	func toggle(at index: Int) -> Celebration? {
		guard isActive, cells.indices.contains(index), !cells[index].isFree else { return nil }
		let marking = cells[index].foundAt == nil
		cells[index].foundAt = marking ? .now : nil

		let lineCount = completedLines.count
		defer { celebratedLines = lineCount }
		if marking && isBlackout { return .blackout }
		if marking && lineCount > celebratedLines { return .bingo(lines: lineCount) }
		return nil
	}

	/// Changes the board's settings and deals a fresh card, clearing any plates spotted on it.
	func changeBoard(difficulty: Difficulty, isRealistic: Bool, center: USState) {
		self.difficulty = difficulty
		self.isRealistic = isRealistic
		centerCode = center.code
		redeal()
	}

	/// Deals a fresh card with the current settings, clearing any plates spotted on it.
	func redeal() {
		guard let center else { return }
		cells = Self.deal(center: center, difficulty: difficulty, realistic: isRealistic)
		celebratedLines = 0
	}

	// MARK: - Dealing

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

	// MARK: - Difficulty

	/// How far afield the dealt states reach. Display details live in `Trip.Difficulty+Display`.
	enum Difficulty: String, Codable, CaseIterable, Identifiable {
		case easy, medium, hard

		var id: Self { self }
	}
}

extension Array where Element == Trip {
	func search(_ query: String) -> Self {
		if query.isEmpty {
			return self
		}
		
		return self.filter { $0.name.localizedCaseInsensitiveContains(query) }
	}
}
